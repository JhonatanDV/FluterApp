import 'package:interview_ai/core/errors/failures.dart';
import 'package:interview_ai/core/utils/either.dart';
import 'package:interview_ai/features/evaluation/domain/entities/evaluation_entity.dart';
import 'package:interview_ai/features/evaluation/domain/repositories/evaluation_repository.dart';
import 'package:interview_ai/features/interview/domain/entities/interview_entity.dart';

class GenerateEvaluationUseCase {
  final EvaluationRepository repository;
  
  GenerateEvaluationUseCase(this.repository);
  
  Future<Either<Failure, EvaluationEntity>> call(InterviewEntity interview) {
    return repository.generateEvaluation(interview);
  }
}
