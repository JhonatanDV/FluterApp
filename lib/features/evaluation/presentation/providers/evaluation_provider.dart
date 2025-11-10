import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:interview_ai/core/providers/app_providers.dart';
import 'package:interview_ai/features/evaluation/domain/entities/evaluation_entity.dart';
import 'package:interview_ai/features/interview/domain/entities/interview_entity.dart';

class EvaluationState {
  final bool isLoading;
  final EvaluationEntity? evaluation;
  final String? error;
  
  const EvaluationState({
    this.isLoading = false,
    this.evaluation,
    this.error,
  });
  
  EvaluationState copyWith({
    bool? isLoading,
    EvaluationEntity? evaluation,
    String? error,
  }) {
    return EvaluationState(
      isLoading: isLoading ?? this.isLoading,
      evaluation: evaluation ?? this.evaluation,
      error: error,
    );
  }
}

class EvaluationNotifier extends StateNotifier<EvaluationState> {
  final Ref ref;
  
  EvaluationNotifier(this.ref) : super(const EvaluationState());
  
  Future<void> generateAndSaveEvaluation(InterviewEntity interview) async {
    state = state.copyWith(isLoading: true, error: null);
    
    final generateUseCase = ref.read(generateEvaluationUseCaseProvider);
    final repository = ref.read(evaluationRepositoryProvider);
    
    if (generateUseCase == null || repository == null) {
      state = state.copyWith(
        isLoading: false,
        error: 'Gemini API service is not available',
      );
      return;
    }
    
    final evaluationResult = await generateUseCase(interview);
    
    await evaluationResult.fold(
      (failure) async {
        state = state.copyWith(isLoading: false, error: failure.message);
      },
      (evaluation) async {
        final saveResult = await repository.saveEvaluation(evaluation);
        
        saveResult.fold(
          (failure) {
            state = state.copyWith(isLoading: false, error: failure.message);
          },
          (savedEvaluation) {
            state = state.copyWith(
              isLoading: false,
              evaluation: savedEvaluation,
              error: null,
            );
          },
        );
      },
    );
  }
  
  Future<void> loadEvaluation(String interviewId) async {
    state = state.copyWith(isLoading: true, error: null);
    
    final repository = ref.read(evaluationRepositoryProvider);
    if (repository == null) {
      state = state.copyWith(
        isLoading: false,
        error: 'Gemini API service is not available',
      );
      return;
    }
    
    final result = await repository.getEvaluationByInterviewId(interviewId);
    
    result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
      },
      (evaluation) {
        state = state.copyWith(
          isLoading: false,
          evaluation: evaluation,
          error: null,
        );
      },
    );
  }
}

final evaluationProvider = StateNotifierProvider<EvaluationNotifier, EvaluationState>((ref) {
  return EvaluationNotifier(ref);
});
