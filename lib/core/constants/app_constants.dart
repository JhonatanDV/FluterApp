import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConstants {
  static const String appName = 'InterviewAI';
  static const String appVersion = '1.0.0';

  static const String hiveBoxName = 'interview_ai_box';
  static const String interviewsBoxName = 'interviews_box';
  static const String cvBoxName = 'cv_box';

  static const int questionsPerInterview = 5;

  static const String geminiModelName = 'gemini-2.0-flash-exp';
  
  // Get API keys from environment variables
  static String get geminiApiKey {
    final key = dotenv.get('GEMINI_API_KEY');
    if (key.isEmpty) {
      throw Exception('GEMINI_API_KEY not found in .env file. Please configure your environment variables.');
    }
    return key;
  }

  // Supabase Configuration
  static String get supabaseUrl {
    final url = dotenv.get('SUPABASE_URL');
    if (url.isEmpty) {
      throw Exception('SUPABASE_URL not found in .env file. Please configure your environment variables.');
    }
    return url;
  }

  static String get supabaseAnonKey {
    final key = dotenv.get('SUPABASE_ANON_KEY');
    if (key.isEmpty) {
      throw Exception('SUPABASE_ANON_KEY not found in .env file. Please configure your environment variables.');
    }
    return key;
  }
}
