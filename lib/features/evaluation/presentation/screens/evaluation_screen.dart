import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:interview_ai/features/evaluation/presentation/providers/evaluation_provider.dart';
import 'package:interview_ai/features/interview/presentation/providers/interview_provider.dart';

class EvaluationScreen extends ConsumerStatefulWidget {
  const EvaluationScreen({super.key});

  @override
  ConsumerState<EvaluationScreen> createState() => _EvaluationScreenState();
}

class _EvaluationScreenState extends ConsumerState<EvaluationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _generateEvaluationIfNeeded();
    });
  }

  void _generateEvaluationIfNeeded() {
    final interviewState = ref.read(interviewProvider);
    final evaluationState = ref.read(evaluationProvider);

    if (interviewState.currentInterview != null &&
        evaluationState.evaluation == null &&
        !evaluationState.isLoading) {
      ref
          .read(evaluationProvider.notifier)
          .generateAndSaveEvaluation(interviewState.currentInterview!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final evaluationState = ref.watch(evaluationProvider);
    final interviewState = ref.watch(interviewProvider);

    if (evaluationState.isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Evaluation'),
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('AI is generating your performance evaluation...'),
            ],
          ),
        ),
      );
    }

    if (evaluationState.evaluation == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Evaluation'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (evaluationState.error != null)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Error: ${evaluationState.error}',
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                ),
              ElevatedButton(
                onPressed: () => context.go('/'),
                child: const Text('Go Home'),
              ),
            ],
          ),
        ),
      );
    }

    final evaluation = evaluationState.evaluation!;
    final interview = interviewState.currentInterview;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Interview Evaluation'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            ref.read(interviewProvider.notifier).resetInterview();
            ref.read(evaluationProvider.notifier).state = const EvaluationState();
            context.go('/');
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  const Icon(
                    Icons.emoji_events,
                    size: 80,
                    color: Colors.amber,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Interview Complete!',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Overall Score: ${evaluation.overallScore.toStringAsFixed(0)}/100',
                    style: const TextStyle(
                      fontSize: 24,
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: 200,
                    height: 200,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: evaluation.overallScore / 100,
                          strokeWidth: 12,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _getScoreColor(evaluation.overallScore),
                          ),
                        ),
                        Center(
                          child: Text(
                            '${evaluation.overallScore.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),
            _buildSection(
              'Strengths',
              Icons.check_circle,
              Colors.green,
              evaluation.strengths,
            ),
            const SizedBox(height: 24),
            _buildSection(
              'Areas for Improvement',
              Icons.trending_up,
              Colors.orange,
              evaluation.weaknesses,
            ),
            const SizedBox(height: 24),
            _buildSection(
              'Recommendations',
              Icons.lightbulb,
              Colors.blue,
              evaluation.recommendations,
            ),
            if (interview != null) ...[
              const SizedBox(height: 48),
              const Divider(),
              const SizedBox(height: 24),
              const Text(
                'Interview Summary',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text('Questions Answered: ${interview.questions.length}'),
              Text('Duration: ${interview.createdAt.toString().split(' ')[0]}'),
            ],
            const SizedBox(height: 48),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    // Clear interview state completely
                    ref.read(interviewProvider.notifier).resetInterview();
                    ref.read(evaluationProvider.notifier).state =
                        const EvaluationState();
                    // Navigate to home and clear navigation stack
                    context.go('/');
                  },
                  icon: const Icon(Icons.home),
                  label: const Text('Go Home'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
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

  Widget _buildSection(
    String title,
    IconData icon,
    Color color,
    List<String> items,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.blue;
    if (score >= 40) return Colors.orange;
    return Colors.red;
  }
}
