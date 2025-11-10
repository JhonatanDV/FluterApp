import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:interview_ai/core/providers/app_providers.dart';
import 'package:interview_ai/features/cv_upload/domain/entities/cv_entity.dart';

class CVUploadState {
  final bool isLoading;
  final CVEntity? currentCV;
  final String? error;
  final List<CVEntity> cvHistory;
  
  const CVUploadState({
    this.isLoading = false,
    this.currentCV,
    this.error,
    this.cvHistory = const [],
  });
  
  CVUploadState copyWith({
    bool? isLoading,
    CVEntity? currentCV,
    String? error,
    List<CVEntity>? cvHistory,
  }) {
    return CVUploadState(
      isLoading: isLoading ?? this.isLoading,
      currentCV: currentCV ?? this.currentCV,
      error: error,
      cvHistory: cvHistory ?? this.cvHistory,
    );
  }
}

class CVUploadNotifier extends StateNotifier<CVUploadState> {
  final Ref ref;
  
  CVUploadNotifier(this.ref) : super(const CVUploadState()) {
    loadCVHistory();
  }
  
  Future<void> loadCVHistory() async {
    final repository = ref.read(cvRepositoryProvider);
    if (repository == null) {
      return;
    }
    
    final result = await repository.getAllCVs();
    
    result.fold(
      (failure) => state = state.copyWith(error: failure.message),
      (cvs) => state = state.copyWith(cvHistory: cvs),
    );
  }
  
  Future<void> uploadAndAnalyzeCV(List<int> pdfBytes, String fileName) async {
    state = state.copyWith(isLoading: true, error: null);
    
    final extractUseCase = ref.read(extractTextFromPDFUseCaseProvider);
    final analyzeUseCase = ref.read(analyzeCVUseCaseProvider);
    final repository = ref.read(cvRepositoryProvider);
    
    if (extractUseCase == null || analyzeUseCase == null || repository == null) {
      state = state.copyWith(
        isLoading: false,
        error: 'Please set up your Gemini API key first',
      );
      return;
    }
    
    final extractResult = await extractUseCase(pdfBytes);
    
    await extractResult.fold(
      (failure) async {
        state = state.copyWith(isLoading: false, error: failure.message);
      },
      (text) async {
        final analyzeResult = await analyzeUseCase(text, fileName);
        
        await analyzeResult.fold(
          (failure) async {
            state = state.copyWith(isLoading: false, error: failure.message);
          },
          (cv) async {
            final saveResult = await repository.saveCV(cv);
            
            saveResult.fold(
              (failure) {
                state = state.copyWith(isLoading: false, error: failure.message);
              },
              (savedCV) {
                state = state.copyWith(
                  isLoading: false,
                  currentCV: savedCV,
                  error: null,
                );
                loadCVHistory();
              },
            );
          },
        );
      },
    );
  }
  
  Future<void> analyzeTextCV(String text, String fileName) async {
    state = state.copyWith(isLoading: true, error: null);
    
    final analyzeUseCase = ref.read(analyzeCVUseCaseProvider);
    final repository = ref.read(cvRepositoryProvider);
    
    if (analyzeUseCase == null || repository == null) {
      state = state.copyWith(
        isLoading: false,
        error: 'Please set up your Gemini API key first',
      );
      return;
    }
    
    final analyzeResult = await analyzeUseCase(text, fileName);
    
    await analyzeResult.fold(
      (failure) async {
        state = state.copyWith(isLoading: false, error: failure.message);
      },
      (cv) async {
        final saveResult = await repository.saveCV(cv);
        
        saveResult.fold(
          (failure) {
            state = state.copyWith(isLoading: false, error: failure.message);
          },
          (savedCV) {
            state = state.copyWith(
              isLoading: false,
              currentCV: savedCV,
              error: null,
            );
            loadCVHistory();
          },
        );
      },
    );
  }
}

final cvUploadProvider = StateNotifierProvider<CVUploadNotifier, CVUploadState>((ref) {
  return CVUploadNotifier(ref);
});
