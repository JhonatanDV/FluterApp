import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:interview_ai/core/constants/app_constants.dart';
import 'package:interview_ai/features/cv_upload/data/datasources/gemini_ai_service.dart';
import 'package:interview_ai/features/trivia/domain/entities/trivia_entity.dart';

abstract class TriviaDataSource {
  Future<List<TriviaQuestion>> getTriviaQuestions();
  Future<List<TriviaQuestion>> getTriviaQuestionsByCategory(String category);
}

class TriviaDataSourceImpl implements TriviaDataSource {
  final GeminiAIService? aiService;

  TriviaDataSourceImpl({this.aiService});

  @override
  Future<List<TriviaQuestion>> getTriviaQuestions() async {
    // Load trivia questions from assets
    final String jsonString = await rootBundle.loadString('assets/trivia_questions.json');
    final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;

    return jsonList.map((json) => TriviaQuestion.fromJson(json as Map<String, dynamic>)).toList();
  }

  @override
  Future<List<TriviaQuestion>> getTriviaQuestionsByCategory(String category) async {
    // Try to generate AI-powered questions first
    if (aiService != null) {
      try {
        final aiQuestions = await aiService!.generateTriviaQuestions(category, 10);
        return aiQuestions.map((q) => TriviaQuestion.fromJson(q)).toList();
      } catch (e) {
        // Fall back to static questions if AI fails
      }
    }

    // Fall back to static questions from assets
    final allQuestions = await getTriviaQuestions();
    return allQuestions.where((question) => question.category.toLowerCase() == category.toLowerCase()).toList();
  }
}
