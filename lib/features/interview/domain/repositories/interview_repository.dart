import 'package:interview_ai/core/errors/failures.dart';
import 'package:interview_ai/core/utils/either.dart';
import 'package:interview_ai/features/interview/domain/entities/interview_entity.dart';

abstract class InterviewRepository {
  Future<Either<Failure, List<InterviewQuestionEntity>>> generateQuestions(String cvText);
  Future<Either<Failure, String>> evaluateResponse(String question, String userResponse);
  Future<Either<Failure, InterviewEntity>> saveInterview(InterviewEntity interview);
  Future<Either<Failure, InterviewEntity?>> getInterview(String id);
  Future<Either<Failure, List<InterviewEntity>>> getAllInterviews();
  Future<Either<Failure, InterviewEntity>> updateInterview(InterviewEntity interview);
}
