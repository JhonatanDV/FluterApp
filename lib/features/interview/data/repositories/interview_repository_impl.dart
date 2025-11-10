import 'package:interview_ai/core/errors/failures.dart';
import 'package:interview_ai/core/utils/either.dart';
import 'package:interview_ai/features/auth/presentation/providers/auth_provider.dart';
import 'package:interview_ai/features/cv_upload/data/datasources/gemini_ai_service.dart';
import 'package:interview_ai/features/interview/data/datasources/interview_supabase_datasource.dart';
import 'package:interview_ai/features/interview/data/models/interview_model.dart';
import 'package:interview_ai/features/interview/domain/entities/interview_entity.dart';
import 'package:interview_ai/features/interview/domain/repositories/interview_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class InterviewRepositoryImpl implements InterviewRepository {
  final GeminiAIService aiService;
  final InterviewSupabaseDatasource interviewDatasource;
  final Ref ref;

  InterviewRepositoryImpl({
    required this.aiService,
    required this.interviewDatasource,
    required this.ref,
  });

  @override
  Future<Either<Failure, List<InterviewQuestionEntity>>> generateQuestions(String cvText) async {
    try {
      final questionMaps = await aiService.generateInterviewQuestions(cvText);
      final questions = questionMaps.map((q) {
        final type = q['type'] == 'multiple_choice' ? QuestionType.multipleChoice : QuestionType.text;
        return InterviewQuestionEntity(
          id: DateTime.now().millisecondsSinceEpoch.toString() + '_' + q.hashCode.toString(),
          text: q['question'] ?? '',
          type: type,
          options: type == QuestionType.multipleChoice ? List<String>.from(q['options'] ?? []) : null,
        );
      }).toList();
      return Right(questions);
    } catch (e) {
      return Left(AIFailure('Failed to generate questions: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, String>> evaluateResponse(
    String question,
    String userResponse,
  ) async {
    try {
      final feedback = await aiService.evaluateResponse(question, userResponse);
      return Right(feedback);
    } catch (e) {
      return Left(AIFailure('Failed to evaluate response: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, InterviewEntity>> saveInterview(
    InterviewEntity interview,
  ) async {
    try {
      final model = InterviewModel.fromEntity(interview);
      final savedInterview = await interviewDatasource.saveInterview(model);
      return Right(savedInterview);
    } catch (e) {
      return Left(CacheFailure('Failed to save interview: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, InterviewEntity?>> getInterview(String id) async {
    try {
      final interview = await interviewDatasource.getInterview(id);
      return Right(interview);
    } catch (e) {
      return Left(CacheFailure('Failed to get interview: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<InterviewEntity>>> getAllInterviews() async {
    try {
      final user = ref.read(currentUserProvider);
      if (user == null) {
        return const Left(AuthFailure('User not authenticated'));
      }

      final interviews = await interviewDatasource.getAllInterviews(user.id);
      return Right(interviews);
    } catch (e) {
      return Left(CacheFailure('Failed to get interviews: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, InterviewEntity>> updateInterview(
    InterviewEntity interview,
  ) async {
    try {
      final model = InterviewModel.fromEntity(interview);
      final updatedInterview = await interviewDatasource.updateInterview(model);
      return Right(updatedInterview);
    } catch (e) {
      return Left(CacheFailure('Failed to update interview: ${e.toString()}'));
    }
  }
}
