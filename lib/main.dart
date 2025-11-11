import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:interview_ai/core/constants/app_constants.dart';
import 'package:interview_ai/core/providers/app_providers.dart';
import 'package:interview_ai/core/providers/language_provider.dart';
import 'package:interview_ai/core/providers/theme_provider.dart';
import 'package:interview_ai/features/auth/presentation/providers/auth_provider.dart';
import 'package:interview_ai/features/interview/presentation/providers/interview_provider.dart';
import 'package:interview_ai/features/evaluation/presentation/providers/evaluation_provider.dart';
import 'package:interview_ai/features/auth/presentation/screens/login_screen.dart';
import 'package:interview_ai/features/cv_upload/presentation/screens/home_screen.dart';
import 'package:interview_ai/features/cv_upload/presentation/screens/generate_cv_screen.dart';
import 'package:interview_ai/features/evaluation/presentation/screens/evaluation_screen.dart';
import 'package:interview_ai/features/interview/presentation/screens/interview_chat_screen.dart';
import 'package:interview_ai/features/interview_history/presentation/screens/interview_history_screen.dart';
import 'package:interview_ai/features/settings/presentation/screens/settings_screen.dart';
import 'package:interview_ai/features/trivia/presentation/screens/trivia_screen.dart';
import 'package:interview_ai/l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables from assets
  await dotenv.load(fileName: ".env");

  await Supabase.initialize(
    url: AppConstants.supabaseUrl,
    anonKey: AppConstants.supabaseAnonKey,
  );

  runApp(
    ProviderScope(
      child: const MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final locale = ref.watch(languageProvider);
    final themeMode = ref.watch(themeProvider);

    final router = GoRouter(
      initialLocation: '/',
      redirect: (context, state) {
        final isAuthenticated = ref.read(isAuthenticatedProvider);
        final isGoingToLogin = state.matchedLocation == '/login';

        if (!isAuthenticated && !isGoingToLogin) {
          return '/login';
        }

        if (isAuthenticated && isGoingToLogin) {
          return '/';
        }

        // Clear interview state when navigating away from interview-related screens
        if (state.matchedLocation == '/' && (state.uri.toString().startsWith('/interview') == false && state.uri.toString().startsWith('/evaluation') == false)) {
          // Reset interview and evaluation state when going home
          Future.microtask(() {
            // Access providers through ref
            final interviewNotifier = ref.read(interviewProvider.notifier);
            final evaluationNotifier = ref.read(evaluationProvider.notifier);
            interviewNotifier.resetInterview();
            evaluationNotifier.state = const EvaluationState();
          });
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/generate-cv',
          builder: (context, state) => const GenerateCVScreen(),
        ),
        GoRoute(
          path: '/interview',
          builder: (context, state) => const InterviewChatScreen(),
        ),
        GoRoute(
          path: '/evaluation',
          builder: (context, state) => const EvaluationScreen(),
        ),
        GoRoute(
          path: '/history',
          builder: (context, state) => const InterviewHistoryScreen(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsScreen(),
        ),
        GoRoute(
          path: '/trivia',
          builder: (context, state) => const TriviaScreen(),
        ),
      ],
    );

    return MaterialApp.router(
      key: ValueKey(locale.languageCode),
      title: 'InterviewAI',
      debugShowCheckedModeBanner: false,
      locale: locale,
      themeMode: themeMode,
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('es'),
      ],
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: router,
    );
  }
}
