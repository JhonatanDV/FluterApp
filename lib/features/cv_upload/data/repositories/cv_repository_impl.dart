import 'package:interview_ai/core/errors/failures.dart';
import 'package:interview_ai/core/utils/either.dart';
import 'package:interview_ai/features/auth/presentation/providers/auth_provider.dart';
import 'package:interview_ai/features/cv_upload/data/datasources/cv_supabase_datasource.dart';
import 'package:interview_ai/features/cv_upload/data/datasources/gemini_ai_service.dart';
import 'package:interview_ai/features/cv_upload/data/models/cv_model.dart';
import 'package:interview_ai/features/cv_upload/domain/entities/cv_entity.dart';
import 'package:interview_ai/features/cv_upload/domain/repositories/cv_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:uuid/uuid.dart';
import 'dart:convert';

class CVRepositoryImpl implements CVRepository {
  final GeminiAIService aiService;
  final CVSupabaseDatasource cvDatasource;
  final Ref ref;

  CVRepositoryImpl({
    required this.aiService,
    required this.cvDatasource,
    required this.ref,
  });

  @override
  Future<Either<Failure, String>> extractTextFromPDF(List<int> pdfBytes) async {
    try {
      final document = PdfDocument(inputBytes: pdfBytes);
      final text = PdfTextExtractor(document).extractText();
      document.dispose();

      if (text.isEmpty) {
        return const Left(FileFailure('No text could be extracted from the PDF'));
      }

      return Right(text);
    } catch (e) {
      return Left(FileFailure('Failed to extract text from PDF: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, CVEntity>> analyzeCV(String cvText, String fileName) async {
    try {
      final analysisResult = await aiService.analyzeCV(cvText);

      List<String> skills = [];
      try {
        final jsonData = json.decode(analysisResult);
        if (jsonData['skills'] is String) {
          skills = (jsonData['skills'] as String)
              .split(',')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList();
        } else if (jsonData['skills'] is List) {
          skills = List<String>.from(jsonData['skills']);
        }
      } catch (_) {
        final skillsMatch = RegExp(r'"skills":\s*"([^"]+)"').firstMatch(analysisResult);
        if (skillsMatch != null) {
          skills = skillsMatch.group(1)!
              .split(',')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList();
        } else {
          skills = ['Programming', 'Problem Solving', 'Communication'];
        }
      }

      final user = ref.read(currentUserProvider);
      if (user == null) {
        return const Left(AuthFailure('User not authenticated'));
      }

      final cv = CVModel(
        id: const Uuid().v4(),
        userId: user.id,
        fileName: fileName,
        extractedText: cvText,
        skills: skills,
        uploadedAt: DateTime.now(),
      );

      return Right(cv);
    } catch (e) {
      return Left(AIFailure('Failed to analyze CV: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, CVEntity>> saveCV(CVEntity cv) async {
    try {
      final model = CVModel.fromEntity(cv);
      final savedCV = await cvDatasource.saveCV(model);
      return Right(savedCV);
    } catch (e) {
      return Left(CacheFailure('Failed to save CV: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, CVEntity?>> getLatestCV() async {
    try {
      final user = ref.read(currentUserProvider);
      if (user == null) {
        return const Left(AuthFailure('User not authenticated'));
      }

      final cv = await cvDatasource.getLatestCV(user.id);
      return Right(cv);
    } catch (e) {
      return Left(CacheFailure('Failed to get latest CV: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<CVEntity>>> getAllCVs() async {
    try {
      final user = ref.read(currentUserProvider);
      if (user == null) {
        return const Left(AuthFailure('User not authenticated'));
      }

      final cvs = await cvDatasource.getAllCVs(user.id);
      return Right(cvs);
    } catch (e) {
      return Left(CacheFailure('Failed to get CVs: ${e.toString()}'));
    }
  }
}
