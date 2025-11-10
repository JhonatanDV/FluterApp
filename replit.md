# InterviewAI - AI-Powered Job Interview Simulator

## Overview
InterviewAI is a comprehensive Flutter application that helps job seekers prepare for interviews using AI-powered CV analysis, voice-based simulated interviews, and personalized feedback.

**Status**: Active Development
**Stack**: 100% Dart/Flutter (No Node.js)
**AI Model**: Google Gemini 2.0 Flash Exp
**Backend**: Supabase
**State Management**: Riverpod
**Architecture**: Clean Architecture

## Recent Changes (November 10, 2025)

### ✅ Completed
- Secured API keys using Replit Secrets (GEMINI_API_KEY from environment)
- Added essential packages: dio, flutter_secure_storage, lottie, flutter_animate, record, camera
- Configured Flutter web to run on port 5000 for Replit webview
- Set up workflow with proper environment variable injection

### 🚧 In Progress
- Implementing ApiService with dio for advanced HTTP operations
- Building AI-powered CV Generator
- Adding voice confidence analysis
- Implementing Lottie animations for better UX

## Project Architecture

```
lib/
├── core/
│   ├── constants/       # App constants (API keys from env vars)
│   ├── errors/          # Error handling
│   ├── providers/       # Riverpod providers
│   └── utils/           # Utility functions
├── features/
│   ├── auth/            # Authentication (Supabase)
│   ├── cv_upload/       # CV upload and AI analysis
│   ├── interview/       # Voice-based interview simulation
│   ├── evaluation/      # Performance evaluation
│   ├── trivia/          # Trivia questions for skill testing
│   └── settings/        # App settings
└── l10n/                # Internationalization (EN/ES)
```

## Key Features

### Current Features
- ✅ CV Upload (PDF & Text)
- ✅ AI-powered CV Analysis with Gemini 2.0 Flash Exp
- ✅ Personalized Interview Questions (5 per session)
- ✅ Real-time AI Feedback on responses
- ✅ Comprehensive Performance Evaluation
- ✅ Voice Input (speech_to_text)
- ✅ Text-to-Speech for interview questions
- ✅ Supabase integration for persistent storage
- ✅ Multi-language support (English/Spanish)
- ✅ Trivia mode for skill practice

### Planned Enhancements
- 🔄 AI-powered CV Generator (auto-create from user input)
- 🔄 Enhanced CV Review with actionable suggestions
- 🔄 Voice confidence scoring (pause detection, speech rate)
- 🔄 Portfolio Generator (AI-created visual layouts)
- 🔄 Dark Mode support
- 🔄 Lottie animations for AI feedback
- 🔄 Adaptive interview difficulty

## Technology Stack

### Core
- **Flutter 3.32.0** - Cross-platform framework
- **Dart 3.8.0** - Programming language
- **Google Generative AI (Gemini 2.0 Flash Exp)** - AI model

### State Management & Architecture
- **Riverpod 2.6.1** - State management
- **Clean Architecture** - Domain/Data/Presentation layers

### Backend & Storage
- **Supabase** - Authentication, database, file storage
- **Hive 2.2.3** - Local NoSQL database

### UI & UX
- **Material 3** - Design system
- **Lottie** - Animations
- **Flutter Animate** - Microinteractions
- **Dash Chat 2** - Chat interface

### AI & Voice
- **speech_to_text** - Voice recognition
- **flutter_tts** - Text-to-speech
- **record** - Audio recording
- **camera** - Video capture

### Network & Storage
- **dio** - Advanced HTTP client
- **flutter_secure_storage** - Secure key storage
- **file_picker** - File selection
- **Syncfusion PDF** - PDF text extraction

## User Preferences

### Development Guidelines
- **100% Dart/Flutter** - No Node.js or JavaScript backend logic
- **AI-First** - Leverage Gemini 2.0 Flash Exp for all AI features
- **Secure by Default** - API keys in Replit Secrets, never in code
- **Clean Architecture** - Maintain separation of concerns
- **Material 3** - Modern UI with animations
- **Accessibility** - Support for voice input, clear typography

### Priority Features
1. **Essential**: CV generation, review, voice interviews
2. **Important**: Confidence scoring, portfolio generator
3. **Nice-to-have**: Video CV, AR portfolio, adaptive interviews

## Environment Variables

The following secrets are required (stored in Replit Secrets):
- `GEMINI_API_KEY` - Google Gemini API key for AI features

Supabase credentials are in `app_constants.dart` (public anon key is safe to commit).

## Development Commands

```bash
# Install dependencies
flutter pub get

# Run code generation (for Hive, Riverpod)
flutter pub run build_runner build --delete-conflicting-outputs

# Run on web (port 5000 for Replit)
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 5000 --dart-define=GEMINI_API_KEY=$GEMINI_API_KEY

# Analyze code
flutter analyze

# Run tests
flutter test
```

## Project Goals

**Primary**: Create a comprehensive, AI-powered interview preparation tool that helps job seekers practice and improve their interview skills through realistic simulations and actionable feedback.

**Secondary**: Showcase advanced Flutter/Dart capabilities including:
- Voice processing (STT, TTS, audio analysis)
- AI integration (Gemini 2.0 Flash Exp)
- Real-time feedback and adaptive difficulty
- Clean architecture at scale
- Multi-modal interaction (text, voice, video)

## Notes

- All AI logic is implemented in Dart (no serverless functions required for basic features)
- For production, consider moving Gemini API calls to a Dart backend proxy (Dart Frog or shelf) to protect API keys
- The app is designed for web first, but architecture supports mobile (Android/iOS) compilation
- Microphone issues are being addressed (pauseFor duration optimization)
