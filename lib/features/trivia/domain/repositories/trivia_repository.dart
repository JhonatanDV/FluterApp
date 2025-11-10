import 'package:interview_ai/features/trivia/domain/entities/trivia_entity.dart';

abstract class TriviaRepository {
  Future<List<TriviaQuestion>> getTriviaQuestions();
  Future<List<TriviaQuestion>> getTriviaQuestionsByCategory(String category);
  Future<TriviaSession> startTriviaSession(List<TriviaQuestion> questions);
  Future<TriviaSession> updateTriviaSession(TriviaSession session);
}
