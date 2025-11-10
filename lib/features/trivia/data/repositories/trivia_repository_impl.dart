import 'package:interview_ai/core/errors/failures.dart';
import 'package:interview_ai/features/trivia/data/datasources/trivia_datasource.dart';
import 'package:interview_ai/features/trivia/domain/entities/trivia_entity.dart';
import 'package:interview_ai/features/trivia/domain/repositories/trivia_repository.dart';

class TriviaRepositoryImpl implements TriviaRepository {
  final TriviaDataSource dataSource;

  TriviaRepositoryImpl(this.dataSource);

  @override
  Future<List<TriviaQuestion>> getTriviaQuestions() async {
    try {
      final questions = await dataSource.getTriviaQuestions();
      return questions;
    } catch (e) {
      throw ServerFailure('Failed to load trivia questions');
    }
  }

  @override
  Future<List<TriviaQuestion>> getTriviaQuestionsByCategory(String category) async {
    try {
      final questions = await dataSource.getTriviaQuestionsByCategory(category);
      return questions;
    } catch (e) {
      throw ServerFailure('Failed to load trivia questions by category');
    }
  }

  @override
  Future<TriviaSession> startTriviaSession(List<TriviaQuestion> questions) async {
    try {
      // Shuffle questions for variety
      final shuffledQuestions = List<TriviaQuestion>.from(questions)..shuffle();

      // Take first 10 questions or all if less than 10
      final sessionQuestions = shuffledQuestions.take(10).toList();

      final session = TriviaSession(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        questions: sessionQuestions,
        startedAt: DateTime.now(),
      );

      return session;
    } catch (e) {
      throw ServerFailure('Failed to start trivia session');
    }
  }

  @override
  Future<TriviaSession> updateTriviaSession(TriviaSession session) async {
    // For now, just return the session as-is since we're not persisting to database
    // In a real app, this would save to local storage or remote database
    return session;
  }
}
