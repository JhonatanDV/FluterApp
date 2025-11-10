import 'package:interview_ai/core/errors/failures.dart';
import 'package:interview_ai/core/utils/either.dart';
import 'package:interview_ai/features/cv_upload/domain/entities/cv_entity.dart';
import 'package:interview_ai/features/cv_upload/domain/repositories/cv_repository.dart';

class AnalyzeCVUseCase {
  final CVRepository repository;
  
  AnalyzeCVUseCase(this.repository);
  
  Future<Either<Failure, CVEntity>> call(String cvText, String fileName) {
    return repository.analyzeCV(cvText, fileName);
  }
}
