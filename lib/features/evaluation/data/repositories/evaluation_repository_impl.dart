import 'package:interview_ai/core/errors/failures.dart';
import 'package:interview_ai/core/utils/either.dart';
import 'package:interview_ai/features/auth/presentation/providers/auth_provider.dart';
import 'package:interview_ai/features/cv_upload/data/datasources/gemini_ai_service.dart';
import 'package:interview_ai/features/evaluation/data/datasources/evaluation_supabase_datasource.dart';
import 'package:interview_ai/features/evaluation/data/models/evaluation_model.dart';
import 'package:interview_ai/features/evaluation/domain/entities/evaluation_entity.dart';
import 'package:interview_ai/features/evaluation/domain/repositories/evaluation_repository.dart';
import 'package:interview_ai/features/interview/domain/entities/interview_entity.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class EvaluationRepositoryImpl implements EvaluationRepository {
  final GeminiAIService aiService;
  final EvaluationSupabaseDatasource evaluationDatasource;
  final Ref ref;

  EvaluationRepositoryImpl({
    required this.aiService,
    required this.evaluationDatasource,
    required this.ref,
  });

  @override
  Future<Either<Failure, EvaluationEntity>> generateEvaluation(
    InterviewEntity interview,
  ) async {
    try {
      final user = ref.read(currentUserProvider);
      if (user == null) {
        return const Left(AuthFailure('User not authenticated'));
      }

      final userResponses = interview.messages
          .where((msg) => msg.isUser)
          .map((msg) => msg.text)
          .toList();

      final result = await aiService.generateFinalEvaluation(
        interview.questions.map((q) => q.text).toList(),
        userResponses,
      );

      final evaluation = EvaluationModel(
        id: const Uuid().v4(),
        userId: user.id,
        interviewId: interview.id,
        strengths: List<String>.from(result['strengths'] ?? []),
        weaknesses: List<String>.from(result['weaknesses'] ?? []),
        recommendations: List<String>.from(result['recommendations'] ?? []),
        overallScore: (result['score'] ?? 70.0).toDouble(),
        createdAt: DateTime.now(),
      );

      return Right(evaluation);
    } catch (e) {
      return Left(AIFailure('Failed to generate evaluation: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, EvaluationEntity>> saveEvaluation(
    EvaluationEntity evaluation,
  ) async {
    try {
      final model = EvaluationModel.fromEntity(evaluation);
      final savedEvaluation = await evaluationDatasource.saveEvaluation(model);
      return Right(savedEvaluation);
    } catch (e) {
      return Left(CacheFailure('Failed to save evaluation: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, EvaluationEntity?>> getEvaluationByInterviewId(
    String interviewId,
  ) async {
    try {
      final evaluation = await evaluationDatasource.getEvaluationByInterviewId(interviewId);
      return Right(evaluation);
    } catch (e) {
      return Left(CacheFailure('Failed to get evaluation: ${e.toString()}'));
    }
  }
}
