import 'package:interview_ai/core/errors/failures.dart';
import 'package:interview_ai/core/utils/either.dart';
import 'package:interview_ai/features/interview/domain/repositories/interview_repository.dart';

class EvaluateResponseUseCase {
  final InterviewRepository repository;
  
  EvaluateResponseUseCase(this.repository);
  
  Future<Either<Failure, String>> call(String question, String userResponse) {
    return repository.evaluateResponse(question, userResponse);
  }
}
