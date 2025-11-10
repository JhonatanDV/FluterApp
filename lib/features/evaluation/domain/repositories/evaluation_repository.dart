import 'package:interview_ai/core/errors/failures.dart';
import 'package:interview_ai/core/utils/either.dart';
import 'package:interview_ai/features/evaluation/domain/entities/evaluation_entity.dart';
import 'package:interview_ai/features/interview/domain/entities/interview_entity.dart';

abstract class EvaluationRepository {
  Future<Either<Failure, EvaluationEntity>> generateEvaluation(InterviewEntity interview);
  Future<Either<Failure, EvaluationEntity>> saveEvaluation(EvaluationEntity evaluation);
  Future<Either<Failure, EvaluationEntity?>> getEvaluationByInterviewId(String interviewId);
}
