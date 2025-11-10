import 'package:interview_ai/core/errors/failures.dart';
import 'package:interview_ai/core/utils/either.dart';
import 'package:interview_ai/features/interview/domain/entities/interview_entity.dart';
import 'package:interview_ai/features/interview/domain/repositories/interview_repository.dart';

class GenerateQuestionsUseCase {
  final InterviewRepository repository;

  GenerateQuestionsUseCase(this.repository);

  Future<Either<Failure, List<InterviewQuestionEntity>>> call(String cvText) {
    return repository.generateQuestions(cvText);
  }
}
