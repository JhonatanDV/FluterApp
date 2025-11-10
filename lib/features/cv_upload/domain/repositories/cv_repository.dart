import 'package:interview_ai/core/errors/failures.dart';
import 'package:interview_ai/core/utils/either.dart';
import 'package:interview_ai/features/cv_upload/domain/entities/cv_entity.dart';

abstract class CVRepository {
  Future<Either<Failure, String>> extractTextFromPDF(List<int> pdfBytes);
  Future<Either<Failure, CVEntity>> analyzeCV(String cvText, String fileName);
  Future<Either<Failure, CVEntity>> saveCV(CVEntity cv);
  Future<Either<Failure, CVEntity?>> getLatestCV();
  Future<Either<Failure, List<CVEntity>>> getAllCVs();
}
