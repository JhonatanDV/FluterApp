import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:interview_ai/features/trivia/domain/entities/trivia_entity.dart';
import 'package:interview_ai/features/trivia/presentation/providers/trivia_provider.dart';

class TriviaScreen extends ConsumerStatefulWidget {
  const TriviaScreen({super.key});

  @override
  ConsumerState<TriviaScreen> createState() => _TriviaScreenState();
}

class _TriviaScreenState extends ConsumerState<TriviaScreen> {
  @override
  Widget build(BuildContext context) {
    final triviaState = ref.watch(triviaProvider);

    if (triviaState.isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Trivia'),
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading trivia questions...'),
            ],
          ),
        ),
      );
    }

    if (triviaState.currentSession == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Trivia'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.quiz,
                size: 80,
                color: Colors.blue,
              ),
              const SizedBox(height: 24),
              const Text(
                'Test Your Knowledge!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Choose a category to start',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 32),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: triviaState.availableCategories.map((category) {
                  return ElevatedButton(
                    onPressed: () async {
                      // Load questions by category using AI
                      await ref.read(triviaProvider.notifier).loadQuestionsByCategory(category);
                      final questions = ref.read(triviaProvider).availableQuestions;
                      if (questions.isNotEmpty) {
                        ref.read(triviaProvider.notifier).startTriviaSession(questions);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    child: Text(category),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              // Removed Random Mix button - now all questions are AI-generated
            ],
          ),
        ),
      );
    }

    final session = triviaState.currentSession!;
    final currentQuestion = ref.read(triviaProvider.notifier).currentQuestion;

    if (session.isCompleted) {
      return _buildCompletionScreen(session);
    }

    if (currentQuestion == null) {
      return const Scaffold(
        body: Center(
          child: Text('No questions available'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trivia Challenge'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue, Colors.purple],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Score: ${session.score}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                LinearProgressIndicator(
                  value: (session.currentQuestionIndex + 1) / session.questions.length,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Question ${session.currentQuestionIndex + 1} of ${session.questions.length}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${((session.currentQuestionIndex + 1) / session.questions.length * 100).round()}% Complete',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Question
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getCategoryColor(currentQuestion.category),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      currentQuestion.category,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Question text
                  Text(
                    currentQuestion.question,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Options
                  ...currentQuestion.options.map((option) {
                    final isSelected = triviaState.selectedAnswer == option;
                    final isCorrect = option == currentQuestion.correctAnswer;
                    final showResult = triviaState.showExplanation;

                    Color? backgroundColor;
                    Color? textColor = Colors.black87;
                    IconData? icon;

                    if (showResult) {
                      if (isCorrect) {
                        backgroundColor = Colors.green.shade100;
                        textColor = Colors.green.shade800;
                        icon = Icons.check_circle;
                      } else if (isSelected && !isCorrect) {
                        backgroundColor = Colors.red.shade100;
                        textColor = Colors.red.shade800;
                        icon = Icons.cancel;
                      } else {
                        backgroundColor = Colors.grey.shade100;
                      }
                    } else if (isSelected) {
                      backgroundColor = Colors.blue.shade100;
                      textColor = Colors.blue.shade800;
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: showResult ? null : () {
                          ref.read(triviaProvider.notifier).answerQuestion(option);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: backgroundColor ?? Colors.white,
                          foregroundColor: textColor,
                          elevation: showResult ? 0 : 2,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: showResult && isCorrect ? Colors.green : Colors.grey.shade300,
                              width: showResult && isCorrect ? 2 : 1,
                            ),
                          ),
                          textStyle: const TextStyle(fontSize: 16),
                        ),
                        child: Row(
                          children: [
                            if (icon != null) ...[
                              Icon(icon, color: textColor),
                              const SizedBox(width: 12),
                            ],
                            Expanded(
                              child: Text(
                                option,
                                textAlign: TextAlign.left,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                  // Explanation
                  if (triviaState.showExplanation) ...[
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                ref.read(triviaProvider.notifier).isCurrentAnswerCorrect
                                    ? Icons.check_circle
                                    : Icons.info,
                                color: ref.read(triviaProvider.notifier).isCurrentAnswerCorrect
                                    ? Colors.green
                                    : Colors.blue,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                ref.read(triviaProvider.notifier).isCurrentAnswerCorrect
                                    ? '¡Correcto!'
                                    : 'Respuesta correcta:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: ref.read(triviaProvider.notifier).isCurrentAnswerCorrect
                                      ? Colors.green
                                      : Colors.blue,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            currentQuestion.explanation,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          ref.read(triviaProvider.notifier).nextQuestion();
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          textStyle: const TextStyle(fontSize: 16),
                        ),
                        child: Text(
                          session.currentQuestionIndex + 1 >= session.questions.length
                              ? 'Ver Resultados'
                              : 'Siguiente Pregunta',
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionScreen(TriviaSession session) {
    final percentage = (session.score / (session.questions.length * 10) * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trivia Complete!'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(
              Icons.emoji_events,
              size: 80,
              color: Colors.amber,
            ),
            const SizedBox(height: 16),
            const Text(
              '¡Trivia Completada!',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Puntuación Final: ${session.score}/${session.questions.length * 10}',
              style: const TextStyle(
                fontSize: 24,
                color: Colors.blue,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '$percentage% Correcto',
              style: TextStyle(
                fontSize: 18,
                color: _getScoreColor(percentage),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: 150,
              height: 150,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: percentage / 100,
                    strokeWidth: 12,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation<Color>(_getScoreColor(percentage)),
                  ),
                  Center(
                    child: Text(
                      '$percentage%',
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    ref.read(triviaProvider.notifier).resetTrivia();
                    context.go('/');
                  },
                  icon: const Icon(Icons.home),
                  label: const Text('Inicio'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    // Restart trivia - load new AI questions for the same category
                    final currentCategory = session.questions.isNotEmpty ? session.questions.first.category : 'Flutter';
                    ref.read(triviaProvider.notifier).loadQuestionsByCategory(currentCategory).then((_) {
                      final questions = ref.read(triviaProvider).availableQuestions;
                      if (questions.isNotEmpty) {
                        ref.read(triviaProvider.notifier).startTriviaSession(questions);
                      }
                    });
                  },
                  icon: const Icon(Icons.replay),
                  label: const Text('Jugar de Nuevo'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'flutter':
        return Colors.blue;
      case 'react':
        return Colors.cyan;
      case 'backend':
        return Colors.green;
      case 'database':
        return Colors.orange;
      case 'git':
        return Colors.red;
      case 'oop':
        return Colors.purple;
      case 'interview skills':
        return Colors.teal;
      case 'agile':
        return Colors.indigo;
      case 'testing':
        return Colors.pink;
      case 'security':
        return Colors.deepOrange;
      default:
        return Colors.grey;
    }
  }

  Color _getScoreColor(int percentage) {
    if (percentage >= 80) return Colors.green;
    if (percentage >= 60) return Colors.blue;
    if (percentage >= 40) return Colors.orange;
    return Colors.red;
  }

  List<TriviaQuestion> _getMockQuestions() {
    // Mock questions for demo - in real app, these would come from the repository
    return [
      TriviaQuestion(
        id: '1',
        question: '¿Cuál es la diferencia principal entre StatefulWidget y StatelessWidget?',
        options: [
          'StatefulWidget puede cambiar su estado, StatelessWidget no puede',
          'StatelessWidget es más rápido',
          'StatefulWidget usa menos memoria',
          'No hay diferencia'
        ],
        correctAnswer: 'StatefulWidget puede cambiar su estado, StatelessWidget no puede',
        explanation: 'Los StatefulWidget pueden cambiar su apariencia en respuesta a eventos, mientras que los StatelessWidget son inmutables.',
        category: 'Flutter',
        difficulty: 2,
      ),
      TriviaQuestion(
        id: '2',
        question: '¿Qué hook se usa para manejar efectos secundarios en React?',
        options: ['useEffect', 'useState', 'useContext', 'useReducer'],
        correctAnswer: 'useEffect',
        explanation: 'useEffect permite ejecutar efectos secundarios en componentes funcionales.',
        category: 'React',
        difficulty: 2,
      ),
      TriviaQuestion(
        id: '3',
        question: '¿Qué significa REST en APIs?',
        options: ['Representational State Transfer', 'Remote Execution Service', 'Real-time Event Streaming', 'Resource Execution and Storage'],
        correctAnswer: 'Representational State Transfer',
        explanation: 'REST es un estilo arquitectónico para diseñar aplicaciones de red.',
        category: 'Backend',
        difficulty: 2,
      ),
    ];
  }

  // Removed hardcoded questions - now using AI-generated questions from Gemini
}
