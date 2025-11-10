import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. See `example/lib/main.dart` for examples.
class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.


  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'InterviewAI'**
  String get appTitle {
    return _localizedValues[localeName]?['appTitle'] ?? 'InterviewAI';
  }

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome {
    return _localizedValues[localeName]?['welcome'] ?? 'Welcome';
  }

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login {
    return _localizedValues[localeName]?['login'] ?? 'Login';
  }

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email {
    return _localizedValues[localeName]?['email'] ?? 'Email';
  }

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password {
    return _localizedValues[localeName]?['password'] ?? 'Password';
  }

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn {
    return _localizedValues[localeName]?['signIn'] ?? 'Sign In';
  }

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp {
    return _localizedValues[localeName]?['signUp'] ?? 'Sign Up';
  }

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home {
    return _localizedValues[localeName]?['home'] ?? 'Home';
  }

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings {
    return _localizedValues[localeName]?['settings'] ?? 'Settings';
  }

  /// No description provided for @interview.
  ///
  /// In en, this message translates to:
  /// **'Interview'**
  String get interview {
    return _localizedValues[localeName]?['interview'] ?? 'Interview';
  }

  /// No description provided for @trivia.
  ///
  /// In en, this message translates to:
  /// **'Trivia'**
  String get trivia {
    return _localizedValues[localeName]?['trivia'] ?? 'Trivia';
  }

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history {
    return _localizedValues[localeName]?['history'] ?? 'History';
  }

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language {
    return _localizedValues[localeName]?['language'] ?? 'Language';
  }

  /// No description provided for @spanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get spanish {
    return _localizedValues[localeName]?['spanish'] ?? 'Spanish';
  }

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english {
    return _localizedValues[localeName]?['english'] ?? 'English';
  }

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome {
    return _localizedValues[localeName]?['backToHome'] ?? 'Back to Home';
  }

  static final Map<String, Map<String, String>> _localizedValues = <String, Map<String, String>>{
    'en': {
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
    },
    'es': {
      'appTitle': 'InterviewAI',
      'welcome': 'Bienvenido',
      'login': 'Iniciar Sesión',
      'email': 'Correo Electrónico',
      'password': 'Contraseña',
      'signIn': 'Iniciar Sesión',
      'signUp': 'Registrarse',
      'home': 'Inicio',
      'settings': 'Configuración',
      'interview': 'Entrevista',
      'trivia': 'Trivia',
      'history': 'Historial',
      'language': 'Idioma',
      'spanish': 'Español',
      'english': 'Inglés',
      'backToHome': 'Volver al Inicio',
    },
  };
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(AppLocalizations(locale.toString()));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
