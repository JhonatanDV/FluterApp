# InterviewAI - AI-Powered Job Interview Simulator

An intelligent Flutter Web application that helps job seekers practice for interviews using AI-powered CV analysis and personalized interview questions.

## 🚀 Features

- **CV Upload & Analysis**: Upload your resume as PDF or text and let AI analyze your skills and experience
- **Personalized Interview Questions**: Get 5 custom interview questions generated based on your CV using Google Gemini AI
- **Interactive Chat Interface**: Practice answering questions in a realistic chat-based interview simulation
- **Real-time AI Feedback**: Receive immediate, constructive feedback on each of your responses
- **Comprehensive Evaluation**: Get a detailed performance report with strengths, weaknesses, and recommendations
- **Local Data Storage**: All your interview history is saved locally using Hive database
- **Clean Architecture**: Built with best practices for maintainability and scalability

## 🏗️ Architecture

This project follows **Clean Architecture** principles with clear separation of concerns:

```
lib/
├── core/
│   ├── constants/       # App-wide constants
│   ├── errors/          # Error handling and failures
│   ├── utils/           # Utility functions
│   └── providers/       # Riverpod dependency injection
│
├── features/
│   ├── cv_upload/
│   │   ├── data/        # Models, datasources, repository implementations
│   │   ├── domain/      # Entities, repository interfaces, use cases
│   │   └── presentation/# UI screens, widgets, state providers
│   │
│   ├── interview/       # Interview simulation feature
│   └── evaluation/      # Performance evaluation feature
│
└── main.dart           # App entry point
```

### Technology Stack

- **Flutter 3.32.0** - Cross-platform UI framework
- **Dart 3.8.0** - Programming language
- **Riverpod 2.6.1** - State management
- **Hive 2.2.3** - Local NoSQL database
- **Google Generative AI (Gemini 1.5 Flash)** - AI-powered analysis
- **Syncfusion Flutter PDF** - PDF text extraction
- **Dash Chat 2** - Chat interface
- **Go Router** - Navigation

## 📦 Installation & Setup

### Prerequisites

- Flutter SDK 3.32.0 or higher
- Dart SDK 3.8.0 or higher
- Google Gemini API Key (free from [Google AI Studio](https://makersuite.google.com/app/apikey))
- Supabase account and project (for cloud features)

### Steps

1. **Clone or download this project**

2. **Configure environment variables**
   ```bash
   cp .env.example .env
   ```
   Edit `.env` and add your actual API keys:
   ```
   GEMINI_API_KEY=your_actual_gemini_api_key
   SUPABASE_URL=your_supabase_project_url
   SUPABASE_ANON_KEY=your_supabase_anon_key
   ```

3. **Install dependencies**
   ```bash
   flutter pub get
   ```

4. **Generate Hive adapters** (already done, but if needed)
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

5. **Run the application**

   **For Web:**
   ```bash
   flutter run -d web-server --web-hostname=0.0.0.0 --web-port=5000
   ```

   **For Android:**
   ```bash
   flutter run -d android
   ```

   **For iOS:**
   ```bash
   flutter run -d ios
   ```

## 🔑 Getting Your Gemini API Key

1. Visit [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Sign in with your Google account
3. Click "Get API Key" or "Create API Key"
4. Copy your API key
5. Paste it in the InterviewAI app when prompted

**Note:** The Gemini API has a generous free tier perfect for testing and personal use.

## 💡 How to Use

1. **Launch the app** - You'll be prompted to enter your Gemini API key on first launch

2. **Upload your CV**
   - Click "Upload PDF Resume" to select a PDF file
   - Or click "Enter CV as Text" to paste your resume directly

3. **Wait for AI Analysis** - The AI will analyze your CV and extract your skills and experience

4. **Start the Interview** - You'll automatically be taken to the interview screen with personalized questions

5. **Answer Questions**
   - Read each question carefully
   - Type your response in the chat interface
   - Submit your answer
   - Receive immediate AI feedback

6. **Complete All Questions** - Answer all 5 interview questions

7. **View Your Evaluation**
   - Click "View Evaluation" after completing the interview
   - Review your:
     - Overall score (0-100)
     - Strengths
     - Areas for improvement
     - Actionable recommendations

8. **Practice Again** - Start a new interview anytime with the same or different CV

## 🎯 Use Cases

- **Job Interview Preparation**: Practice before your real interview
- **Skill Assessment**: Understand your strengths and weaknesses
- **CV Optimization**: See how AI interprets your resume
- **Communication Practice**: Improve how you articulate your experience
- **Confidence Building**: Get comfortable with interview scenarios

## 📱 Mobile App Compilation

This codebase is fully compatible with Android and iOS builds:

### For Android:
```bash
flutter build apk --release
```

### For iOS:
```bash
flutter build ios --release
```

The Clean Architecture ensures the code works identically across all platforms.

## 🗂️ Project Structure

### Data Layer
- **Models**: Hive-compatible data models with JSON serialization
- **Datasources**: Gemini AI service integration
- **Repositories**: Implementation of repository interfaces

### Domain Layer
- **Entities**: Pure business objects
- **Repositories**: Abstract interfaces
- **Use Cases**: Single-responsibility business logic

### Presentation Layer
- **Providers**: Riverpod state management
- **Screens**: UI pages (Home, Interview, Evaluation)
- **Widgets**: Reusable UI components

## 🔐 Privacy & Data

- All interview data is stored locally on your device using Hive
- Your CV text is sent to Google Gemini API for analysis
- No data is stored on external servers (except Google's API processing)
- You can delete local data by clearing app storage

## 🛠️ Development

### Running Tests
```bash
flutter test
```

### Analyzing Code
```bash
flutter analyze
```

### Code Generation
```bash
flutter pub run build_runner build
```

## 📝 License

This project is for educational and personal use.

## 🤝 Contributing

This is an educational project. Feel free to fork and modify for your own needs!

## 🐛 Troubleshooting

**API Key Issues:**
- Make sure you've entered a valid Gemini API key
- Check your API key at [Google AI Studio](https://makersuite.google.com/app/apikey)
- Ensure you have internet connectivity

**PDF Upload Issues:**
- Ensure your PDF contains selectable text (not scanned images)
- Try using the "Enter CV as Text" option instead

**Build Issues:**
- Run `flutter clean` then `flutter pub get`
- Regenerate code: `flutter pub run build_runner build --delete-conflicting-outputs`

## 📧 Support

For issues or questions, please check the troubleshooting section above.

---

**Built with ❤️ using Flutter and Google Gemini AI**
