import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:interview_ai/core/errors/failures.dart';
import 'package:interview_ai/core/providers/app_providers.dart';
import 'package:interview_ai/features/trivia/domain/entities/trivia_entity.dart';
import 'package:interview_ai/features/trivia/domain/repositories/trivia_repository.dart';

class TriviaState {
  final bool isLoading;
  final TriviaSession? currentSession;
  final String? error;
  final bool showExplanation;
  final String? selectedAnswer;
  final List<String> availableCategories;
  final List<TriviaQuestion> availableQuestions;

  const TriviaState({
    this.isLoading = false,
    this.currentSession,
    this.error,
    this.showExplanation = false,
    this.selectedAnswer,
    this.availableCategories = const [],
    this.availableQuestions = const [],
  });

  TriviaState copyWith({
    bool? isLoading,
    TriviaSession? currentSession,
    String? error,
    bool? showExplanation,
    String? selectedAnswer,
    List<String>? availableCategories,
    List<TriviaQuestion>? availableQuestions,
  }) {
    return TriviaState(
      isLoading: isLoading ?? this.isLoading,
      currentSession: currentSession ?? this.currentSession,
      error: error ?? this.error,
      showExplanation: showExplanation ?? this.showExplanation,
      selectedAnswer: selectedAnswer ?? this.selectedAnswer,
      availableCategories: availableCategories ?? this.availableCategories,
      availableQuestions: availableQuestions ?? this.availableQuestions,
    );
  }
}

class TriviaNotifier extends StateNotifier<TriviaState> {
  final TriviaRepository? repository;

  TriviaNotifier(this.repository) : super(const TriviaState()) {
    _loadAvailableCategories();
  }

  void _loadAvailableCategories() {
    // Extract unique categories from questions
    // For now, we'll hardcode them based on the JSON file
    state = state.copyWith(availableCategories: [
      'Flutter',
      'React',
      'Backend',
      'Database',
      'Git',
      'OOP',
      'Interview Skills',
      'Agile',
      'Testing',
      'Security',
      'Dart',
    ]);
  }

  Future<void> startTriviaSession(List<TriviaQuestion> questions) async {
    state = state.copyWith(isLoading: true, error: null);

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

      state = state.copyWith(
        isLoading: false,
        currentSession: session,
        showExplanation: false,
        selectedAnswer: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to start trivia session: $e',
      );
    }
  }

  void answerQuestion(String answer) {
    if (state.currentSession == null) return;

    final currentQuestion = state.currentSession!.questions[state.currentSession!.currentQuestionIndex];
    final isCorrect = answer == currentQuestion.correctAnswer;

    final newScore = isCorrect ? state.currentSession!.score + 10 : state.currentSession!.score;

    state = state.copyWith(
      selectedAnswer: answer,
      showExplanation: true,
      currentSession: state.currentSession!.copyWith(score: newScore),
    );
  }

  void nextQuestion() {
    if (state.currentSession == null) return;

    final nextIndex = state.currentSession!.currentQuestionIndex + 1;
    final isCompleted = nextIndex >= state.currentSession!.questions.length;

    if (isCompleted) {
      state = state.copyWith(
        currentSession: state.currentSession!.copyWith(
          isCompleted: true,
          completedAt: DateTime.now(),
        ),
        showExplanation: false,
        selectedAnswer: null,
      );
    } else {
      state = state.copyWith(
        currentSession: state.currentSession!.copyWith(currentQuestionIndex: nextIndex),
        showExplanation: false,
        selectedAnswer: null,
      );
    }
  }

  void resetTrivia() {
    state = const TriviaState();
  }

  bool get isCurrentAnswerCorrect {
    if (state.currentSession == null || state.selectedAnswer == null) return false;
    final currentQuestion = state.currentSession!.questions[state.currentSession!.currentQuestionIndex];
    return state.selectedAnswer == currentQuestion.correctAnswer;
  }

  TriviaQuestion? get currentQuestion {
    if (state.currentSession == null) return null;
    if (state.currentSession!.currentQuestionIndex >= state.currentSession!.questions.length) return null;
    return state.currentSession!.questions[state.currentSession!.currentQuestionIndex];
  }

  int get totalQuestions => state.currentSession?.questions.length ?? 0;
  int get currentQuestionIndex => state.currentSession?.currentQuestionIndex ?? 0;
  int get score => state.currentSession?.score ?? 0;
  bool get isCompleted => state.currentSession?.isCompleted ?? false;
  List<TriviaQuestion> get availableQuestions => state.availableQuestions;

  Future<void> loadQuestionsByCategory(String category) async {
    if (repository == null) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final questions = await repository!.getTriviaQuestionsByCategory(category);
      state = state.copyWith(
        isLoading: false,
        availableQuestions: questions,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load questions: $e',
      );
    }
  }
}

final triviaProvider = StateNotifierProvider<TriviaNotifier, TriviaState>((ref) {
  final repository = ref.watch(triviaRepositoryProvider);
  return TriviaNotifier(repository);
});
