import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:interview_ai/core/constants/app_constants.dart';
import 'package:interview_ai/core/providers/app_providers.dart';
import 'package:interview_ai/core/providers/language_provider.dart';
import 'package:interview_ai/features/auth/presentation/providers/auth_provider.dart';
import 'package:interview_ai/features/interview/presentation/providers/interview_provider.dart';
import 'package:interview_ai/features/evaluation/presentation/providers/evaluation_provider.dart';
import 'package:interview_ai/features/auth/presentation/screens/login_screen.dart';
import 'package:interview_ai/features/cv_upload/presentation/screens/home_screen.dart';
import 'package:interview_ai/features/evaluation/presentation/screens/evaluation_screen.dart';
import 'package:interview_ai/features/interview/presentation/screens/interview_chat_screen.dart';
import 'package:interview_ai/features/interview_history/presentation/screens/interview_history_screen.dart';
import 'package:interview_ai/features/settings/presentation/screens/settings_screen.dart';
import 'package:interview_ai/features/trivia/presentation/screens/trivia_screen.dart';
import 'package:interview_ai/l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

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
      title: 'InterviewAI',
      debugShowCheckedModeBanner: false,
      locale: locale,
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
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
          iconTheme: IconThemeData(color: Colors.white),
        ),
        cardTheme: CardThemeData(
          elevation: 3,
          shadowColor: Colors.blue.withOpacity(0.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 2,
            shadowColor: Colors.blue.withOpacity(0.3),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.blue, width: 2),
          ),
          filled: true,
          fillColor: Colors.grey.shade50,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
      ),
      routerConfig: router,
    );
  }
}
