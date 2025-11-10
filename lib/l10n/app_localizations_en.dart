import 'app_localizations.dart';

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'InterviewAI';

  @override
  String get welcome => 'Welcome';

  @override
  String get login => 'Login';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign In';

  @override
  String get signUp => 'Sign Up';

  @override
  String get home => 'Home';

  @override
  String get settings => 'Settings';

  @override
  String get interview => 'Interview';

  @override
  String get trivia => 'Trivia';

  @override
  String get history => 'History';

  @override
  String get language => 'Language';

  @override
  String get spanish => 'Spanish';

  @override
  String get english => 'English';

  @override
  String get backToHome => 'Back to Home';

  Map<String, String> get _localizedValues => <String, String>{
    'appTitle': 'InterviewAI',
    'welcome': 'Welcome',
    'login': 'Login',
    'email': 'Email',
    'password': 'Password',
    'signIn': 'Sign In',
    'signUp': 'Sign Up',
    'home': 'Home',
    'settings': 'Settings',
    'interview': 'Interview',
    'trivia': 'Trivia',
    'history': 'History',
    'language': 'Language',
    'spanish': 'Spanish',
    'english': 'English',
    'backToHome': 'Back to Home',
  };
}
