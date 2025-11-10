import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:interview_ai/core/providers/app_providers.dart';
import 'package:interview_ai/features/interview/domain/entities/interview_entity.dart';
import 'package:uuid/uuid.dart';
import 'package:interview_ai/features/auth/presentation/providers/auth_provider.dart';
import 'package:interview_ai/features/interview/data/services/audio_service.dart';

class InterviewState {
  final bool isLoading;
  final InterviewEntity? currentInterview;
  final String? error;
  final List<InterviewEntity> interviewHistory;
  final int currentQuestionIndex;
  final bool isGeneratingFeedback;
  final bool isListening;
  final bool isSpeaking;

  const InterviewState({
    this.isLoading = false,
    this.currentInterview,
    this.error,
    this.interviewHistory = const [],
    this.currentQuestionIndex = 0,
    this.isGeneratingFeedback = false,
    this.isListening = false,
    this.isSpeaking = false,
  });

  InterviewState copyWith({
    bool? isLoading,
    InterviewEntity? currentInterview,
    String? error,
    List<InterviewEntity>? interviewHistory,
    int? currentQuestionIndex,
    bool? isGeneratingFeedback,
    bool? isListening,
    bool? isSpeaking,
  }) {
    return InterviewState(
      isLoading: isLoading ?? this.isLoading,
      currentInterview: currentInterview ?? this.currentInterview,
      error: error,
      interviewHistory: interviewHistory ?? this.interviewHistory,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      isGeneratingFeedback: isGeneratingFeedback ?? this.isGeneratingFeedback,
      isListening: isListening ?? this.isListening,
      isSpeaking: isSpeaking ?? this.isSpeaking,
    );
  }
}

class InterviewNotifier extends StateNotifier<InterviewState> {
  final Ref ref;
  final AudioService _audioService = AudioService();

  InterviewNotifier(this.ref) : super(const InterviewState()) {
    _initializeAudio();
    loadInterviewHistory();
  }

  Future<void> _initializeAudio() async {
    final initialized = await _audioService.initialize();
    if (!initialized) {
      state = state.copyWith(error: 'Audio services not available');
    }
  }

  Future<void> loadInterviewHistory() async {
    final repository = ref.read(interviewRepositoryProvider);
    if (repository == null) return;

    final result = await repository.getAllInterviews();

    result.fold(
      (failure) => state = state.copyWith(error: failure.message),
      (interviews) => state = state.copyWith(interviewHistory: interviews),
    );
  }

  Future<void> startInterview(String cvId, String cvText) async {
    state = state.copyWith(isLoading: true, error: null);

    final generateQuestionsUseCase = ref.read(generateQuestionsUseCaseProvider);
    final repository = ref.read(interviewRepositoryProvider);

    if (generateQuestionsUseCase == null || repository == null) {
      state = state.copyWith(
        isLoading: false,
        error: 'Gemini API service is not available',
      );
      return;
    }

    final questionsResult = await generateQuestionsUseCase(cvText);

    await questionsResult.fold(
      (failure) async {
        state = state.copyWith(isLoading: false, error: failure.message);
      },
      (questions) async {
        final user = ref.read(currentUserProvider);
        if (user == null) {
          state = state.copyWith(
            isLoading: false,
            error: 'User not authenticated',
          );
          return;
        }

        final interview = InterviewEntity(
          id: const Uuid().v4(),
          userId: user.id,
          cvId: cvId,
          questions: questions,
          messages: [],
          createdAt: DateTime.now(),
          status: InterviewStatus.inProgress,
        );

        final saveResult = await repository.saveInterview(interview);

        saveResult.fold(
          (failure) {
            state = state.copyWith(isLoading: false, error: failure.message);
          },
          (savedInterview) {
            final firstMessage = InterviewMessageEntity(
              id: const Uuid().v4(),
              text: questions[0].text,
              isUser: false,
              timestamp: DateTime.now(),
            );

            final updatedInterview = savedInterview.copyWith(
              messages: [firstMessage],
            );

            state = state.copyWith(
              isLoading: false,
              currentInterview: updatedInterview,
              currentQuestionIndex: 0,
              error: null,
            );
          },
        );
      },
    );
  }

  Future<void> submitResponse(String response) async {
    if (state.currentInterview == null) return;

    state = state.copyWith(isGeneratingFeedback: true);

    final repository = ref.read(interviewRepositoryProvider);
    final evaluateUseCase = ref.read(evaluateResponseUseCaseProvider);

    if (repository == null || evaluateUseCase == null) {
      state = state.copyWith(
        isGeneratingFeedback: false,
        error: 'Gemini API service is not available',
      );
      return;
    }

    final currentQuestion = state.currentInterview!.questions[state.currentQuestionIndex].text;

    final userMessage = InterviewMessageEntity(
      id: const Uuid().v4(),
      text: response,
      isUser: true,
      timestamp: DateTime.now(),
    );

    var updatedMessages = [...state.currentInterview!.messages, userMessage];
    var updatedInterview = state.currentInterview!.copyWith(messages: updatedMessages);

    state = state.copyWith(currentInterview: updatedInterview);

    final feedbackResult = await evaluateUseCase(currentQuestion, response);

    await feedbackResult.fold(
      (failure) async {
        state = state.copyWith(isGeneratingFeedback: false, error: failure.message);
      },
      (feedback) async {
        final feedbackMessage = InterviewMessageEntity(
          id: const Uuid().v4(),
          text: feedback,
          isUser: false,
          timestamp: DateTime.now(),
          feedback: feedback,
        );

        updatedMessages = [...updatedMessages, feedbackMessage];

        final nextQuestionIndex = state.currentQuestionIndex + 1;

        if (nextQuestionIndex < state.currentInterview!.questions.length) {
          final nextQuestion = state.currentInterview!.questions[nextQuestionIndex];
          final nextQuestionMessage = InterviewMessageEntity(
            id: const Uuid().v4(),
            text: nextQuestion.text,
            isUser: false,
            timestamp: DateTime.now(),
          );

          updatedMessages = [...updatedMessages, nextQuestionMessage];

          updatedInterview = state.currentInterview!.copyWith(
            messages: updatedMessages,
          );

          await repository.updateInterview(updatedInterview);

          state = state.copyWith(
            currentInterview: updatedInterview,
            currentQuestionIndex: nextQuestionIndex,
            isGeneratingFeedback: false,
          );
        } else {
          updatedInterview = state.currentInterview!.copyWith(
            messages: updatedMessages,
            status: InterviewStatus.completed,
          );

          await repository.updateInterview(updatedInterview);

          state = state.copyWith(
            currentInterview: updatedInterview,
            isGeneratingFeedback: false,
          );
        }
      },
    );
  }

  Future<void> startVoiceInput() async {
    if (state.isListening) return;

    state = state.copyWith(isListening: true);

    try {
      final recognizedText = await _audioService.listenForSpeech();

      if (recognizedText != null && recognizedText.isNotEmpty) {
        await submitResponse(recognizedText);
      } else {
        // If no speech was recognized, show a message but don't submit empty response
        state = state.copyWith(
          isListening: false,
          error: 'No speech detected. Please try again.',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isListening: false,
        error: 'Voice recognition failed: $e',
      );
    } finally {
      state = state.copyWith(isListening: false);
    }
  }

  Future<void> speakCurrentQuestion() async {
    if (state.currentInterview == null || state.isSpeaking) return;

    final currentQuestion = state.currentInterview!.questions[state.currentQuestionIndex].text;
    state = state.copyWith(isSpeaking: true);

    try {
      await _audioService.speak(currentQuestion);
    } catch (e) {
      state = state.copyWith(
        isSpeaking: false,
        error: 'Text-to-speech failed: $e',
      );
    } finally {
      state = state.copyWith(isSpeaking: false);
    }
  }

  Future<void> stopSpeaking() async {
    await _audioService.stopSpeaking();
    state = state.copyWith(isSpeaking: false);
  }

  Future<void> stopListening() async {
    await _audioService.stopListening();
    state = state.copyWith(isListening: false);
  }

  void resetInterview() {
    _audioService.dispose();
    state = const InterviewState();
  }

  @override
  void dispose() {
    _audioService.dispose();
    super.dispose();
  }
}

final interviewProvider = StateNotifierProvider<InterviewNotifier, InterviewState>((ref) {
  return InterviewNotifier(ref);
});
