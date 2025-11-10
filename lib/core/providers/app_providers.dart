import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:interview_ai/core/constants/app_constants.dart';
import 'package:interview_ai/features/auth/data/datasources/auth_service.dart';
import 'package:interview_ai/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:interview_ai/features/auth/domain/repositories/auth_repository.dart';
import 'package:interview_ai/features/cv_upload/data/datasources/cv_supabase_datasource.dart';
import 'package:interview_ai/features/cv_upload/data/datasources/gemini_ai_service.dart';
import 'package:interview_ai/features/cv_upload/data/repositories/cv_repository_impl.dart';
import 'package:interview_ai/features/cv_upload/domain/repositories/cv_repository.dart';
import 'package:interview_ai/features/cv_upload/domain/usecases/analyze_cv_usecase.dart';
import 'package:interview_ai/features/cv_upload/domain/usecases/extract_text_from_pdf_usecase.dart';
import 'package:interview_ai/features/evaluation/data/datasources/evaluation_supabase_datasource.dart';
import 'package:interview_ai/features/evaluation/data/repositories/evaluation_repository_impl.dart';
import 'package:interview_ai/features/evaluation/domain/repositories/evaluation_repository.dart';
import 'package:interview_ai/features/evaluation/domain/usecases/generate_evaluation_usecase.dart';
import 'package:interview_ai/features/interview/data/datasources/interview_supabase_datasource.dart';
import 'package:interview_ai/features/interview/data/repositories/interview_repository_impl.dart';
import 'package:interview_ai/features/interview/domain/repositories/interview_repository.dart';
import 'package:interview_ai/features/interview/domain/usecases/evaluate_response_usecase.dart';
import 'package:interview_ai/features/interview/domain/usecases/generate_questions_usecase.dart';
import 'package:interview_ai/features/trivia/data/datasources/trivia_datasource.dart';
import 'package:interview_ai/features/trivia/data/repositories/trivia_repository_impl.dart';
import 'package:interview_ai/features/trivia/domain/repositories/trivia_repository.dart';

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

final geminiApiKeyProvider = Provider<String>((ref) => AppConstants.geminiApiKey);

final geminiAIServiceProvider = Provider<GeminiAIService>((ref) {
  final apiKey = ref.watch(geminiApiKeyProvider);
  return GeminiAIService(apiKey);
});

final authServiceProvider = Provider<AuthService>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  return AuthService(supabase);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthRepositoryImpl(authService);
});

final cvSupabaseDatasourceProvider = Provider<CVSupabaseDatasource>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  return CVSupabaseDatasource(supabase);
});

final interviewSupabaseDatasourceProvider = Provider<InterviewSupabaseDatasource>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  return InterviewSupabaseDatasource(supabase);
});

final evaluationSupabaseDatasourceProvider = Provider<EvaluationSupabaseDatasource>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  return EvaluationSupabaseDatasource(supabase);
});

final cvRepositoryProvider = Provider<CVRepository>((ref) {
  final aiService = ref.watch(geminiAIServiceProvider);
  final cvDatasource = ref.watch(cvSupabaseDatasourceProvider);

  return CVRepositoryImpl(
    aiService: aiService,
    cvDatasource: cvDatasource,
    ref: ref,
  );
});

final interviewRepositoryProvider = Provider<InterviewRepository>((ref) {
  final aiService = ref.watch(geminiAIServiceProvider);
  final interviewDatasource = ref.watch(interviewSupabaseDatasourceProvider);

  return InterviewRepositoryImpl(
    aiService: aiService,
    interviewDatasource: interviewDatasource,
    ref: ref,
  );
});

final evaluationRepositoryProvider = Provider<EvaluationRepository>((ref) {
  final aiService = ref.watch(geminiAIServiceProvider);
  final evaluationDatasource = ref.watch(evaluationSupabaseDatasourceProvider);

  return EvaluationRepositoryImpl(
    aiService: aiService,
    evaluationDatasource: evaluationDatasource,
    ref: ref,
  );
});

final extractTextFromPDFUseCaseProvider = Provider<ExtractTextFromPDFUseCase>((ref) {
  final repository = ref.watch(cvRepositoryProvider);
  return ExtractTextFromPDFUseCase(repository);
});

final analyzeCVUseCaseProvider = Provider<AnalyzeCVUseCase>((ref) {
  final repository = ref.watch(cvRepositoryProvider);
  return AnalyzeCVUseCase(repository);
});

final generateQuestionsUseCaseProvider = Provider<GenerateQuestionsUseCase>((ref) {
  final repository = ref.watch(interviewRepositoryProvider);
  return GenerateQuestionsUseCase(repository);
});

final evaluateResponseUseCaseProvider = Provider<EvaluateResponseUseCase>((ref) {
  final repository = ref.watch(interviewRepositoryProvider);
  return EvaluateResponseUseCase(repository);
});

final generateEvaluationUseCaseProvider = Provider<GenerateEvaluationUseCase>((ref) {
  final repository = ref.watch(evaluationRepositoryProvider);
  return GenerateEvaluationUseCase(repository);
});

final triviaDataSourceProvider = Provider<TriviaDataSource>((ref) {
  final aiService = ref.watch(geminiAIServiceProvider);
  return TriviaDataSourceImpl(aiService: aiService);
});

final triviaRepositoryProvider = Provider<TriviaRepository>((ref) {
  final dataSource = ref.watch(triviaDataSourceProvider);
  return TriviaRepositoryImpl(dataSource);
});
