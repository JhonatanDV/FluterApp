# TODO List for App Improvements

## Trivia Feature Implementation
- [x] Add getTriviaQuestionsByCategory method to TriviaDataSource
- [x] Add getTriviaQuestionsByCategory method to TriviaRepository
- [x] Implement getTriviaQuestionsByCategory in TriviaRepositoryImpl
- [x] Add availableCategories to TriviaState
- [x] Load available categories in TriviaNotifier
- [x] Update TriviaScreen to show category selection buttons
- [x] Add _getMockQuestionsByCategory and _getAllMockQuestions methods to TriviaScreen

## Settings Screen Updates
- [ ] Add back/exit button to settings AppBar
- [ ] Integrate languageProvider for global language changes
- [ ] Remove the About section content

## Main App Localization
- [ ] Update main.dart to use dynamic locale from languageProvider
- [ ] Add localizationsDelegates for flutter_localizations

## Interview Chat Screen Fixes
- [ ] Fix RenderFlex overflow in the completed interview Row (around line 199)

## Gemini AI Service Improvements
- [ ] Add retry logic with exponential backoff for 429 Too Many Requests errors

## Microphone/Voice Input Fixes
- [ ] Investigate and fix microphone activation issue (stops after <1 second)
- [ ] Adjust pauseFor duration or improve speech recognition handling
