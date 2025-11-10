class AppConstants {
  static const String appName = 'InterviewAI';
  static const String appVersion = '1.0.0';

  static const String hiveBoxName = 'interview_ai_box';
  static const String interviewsBoxName = 'interviews_box';
  static const String cvBoxName = 'cv_box';

  static const int questionsPerInterview = 5;

  static const String geminiModelName = 'gemini-2.0-flash-exp';
  
  // Get API keys from environment variables (Replit Secrets)
  static String get geminiApiKey => 
      const String.fromEnvironment('GEMINI_API_KEY', 
        defaultValue: 'AIzaSyAuAAcTYB5jVqc2iyHMUUZ1Xa2w4-2tiUo');

  // Supabase Configuration
  static const String supabaseUrl = 'https://yvtyvojjrsfdacrezgiz.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inl2dHl2b2pqcnNmZGFjcmV6Z2l6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjIyMTM3ODQsImV4cCI6MjA3Nzc4OTc4NH0.jJxJfYh1lgFx4WqnnfcW72Xv6O7-kvhjHspeQDzyX6Y';
}
