import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:convert';
import 'package:interview_ai/core/constants/app_constants.dart';
import 'package:interview_ai/features/cv_upload/data/datasources/cv_generator_service.dart';
import 'package:interview_ai/features/cv_upload/data/datasources/gemini_ai_service.dart';
import 'package:interview_ai/core/widgets/lottie_loading.dart';

final cvReviewProvider = StateNotifierProvider<CVReviewNotifier, CVReviewState>((ref) {
  return CVReviewNotifier();
});

class CVReviewState {
  final bool isLoading;
  final String? error;
  final Map<String, dynamic>? review;
  final String? enhancedCV;
  
  const CVReviewState({
    this.isLoading = false,
    this.error,
    this.review,
    this.enhancedCV,
  });
  
  CVReviewState copyWith({
    bool? isLoading,
    String? error,
    Map<String, dynamic>? review,
    String? enhancedCV,
  }) {
    return CVReviewState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      review: review ?? this.review,
      enhancedCV: enhancedCV ?? this.enhancedCV,
    );
  }
}

class CVReviewNotifier extends StateNotifier<CVReviewState> {
  CVReviewNotifier() : super(const CVReviewState());
  
  Future<void> reviewCV(String cvText) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final geminiService = GeminiAIService(AppConstants.geminiApiKey);
      final cvGeneratorService = CVGeneratorService(AppConstants.geminiApiKey);
      
      final analysisString = await geminiService.analyzeCV(cvText);
      
      Map<String, dynamic> analysisMap = {};
      try {
        final jsonStart = analysisString.indexOf('{');
        final jsonEnd = analysisString.lastIndexOf('}') + 1;
        if (jsonStart != -1 && jsonEnd > jsonStart) {
          final jsonString = analysisString.substring(jsonStart, jsonEnd);
          analysisMap = json.decode(jsonString) as Map<String, dynamic>;
        }
      } catch (_) {
        // Parsing failed, will apply fallback below
      }
      
      if (analysisMap.isEmpty) {
        analysisMap = {
          'skills': 'Habilidades detectadas del CV',
          'experiences': 'Experiencias analizadas del currículum',
          'level': 'Mid'
        };
      }
      
      final enhancedResult = await cvGeneratorService.enhanceCV(cvText);
      
      final combinedReview = {
        ...analysisMap,
        'score': enhancedResult['score'],
        'improvements': enhancedResult['improvements'],
        'suggestions': enhancedResult['suggestions'],
      };
      
      state = state.copyWith(
        isLoading: false,
        review: combinedReview,
        enhancedCV: enhancedResult['enhancedCV'] as String?,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error al analizar el CV: ${e.toString()}',
      );
    }
  }
  
  void applySuggestion(String originalCV, String suggestion) {
    state = state.copyWith(
      enhancedCV: state.enhancedCV != null 
          ? '${state.enhancedCV!}\n\n$suggestion' 
          : suggestion,
    );
  }
}

class CVReviewScreen extends ConsumerStatefulWidget {
  final String cvText;
  
  const CVReviewScreen({
    super.key,
    required this.cvText,
  });

  @override
  ConsumerState<CVReviewScreen> createState() => _CVReviewScreenState();
}

class _CVReviewScreenState extends ConsumerState<CVReviewScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(cvReviewProvider.notifier).reviewCV(widget.cvText);
    });
  }

  @override
  Widget build(BuildContext context) {
    final reviewState = ref.watch(cvReviewProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Revisión de CV con IA'),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: reviewState.isLoading
          ? const LottieAIThinking(
              message: 'Analizando tu CV con IA...',
              size: 150,
            )
          : reviewState.error != null
              ? LottieError(message: reviewState.error)
              : reviewState.review != null
                  ? _buildReviewContent(reviewState.review!)
                  : const Center(child: Text('No hay datos de revisión')),
      floatingActionButton: reviewState.enhancedCV != null
          ? FloatingActionButton.extended(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('CV Mejorado'),
                    content: SingleChildScrollView(
                      child: Text(reviewState.enhancedCV!),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cerrar'),
                      ),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('CV mejorado aplicado'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        },
                        icon: const Icon(Icons.check),
                        label: const Text('Aplicar'),
                      ),
                    ],
                  ),
                );
              },
              icon: const Icon(Icons.preview),
              label: const Text('Ver CV Mejorado'),
            )
          : null,
    );
  }

  Widget _buildReviewContent(Map<String, dynamic> review) {
    final score = review['score'] ?? 70;
    final improvements = review['improvements'] as List<dynamic>? ?? [];
    final suggestions = review['suggestions'] as List<dynamic>? ?? [];
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildScoreCard(score).animate().fadeIn(duration: 300.ms).slideY(begin: -0.2),
          const SizedBox(height: 24),
          
          if (improvements.isNotEmpty) ...[
            Text(
              '✨ Mejoras Aplicadas',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 12),
            ...improvements.asMap().entries.map((entry) {
              final index = entry.key;
              final improvement = entry.value;
              return _buildImprovementCard(improvement.toString(), index)
                  .animate(delay: Duration(milliseconds: 300 + (index * 100)))
                  .fadeIn()
                  .slideX(begin: -0.2);
            }).toList(),
            const SizedBox(height: 24),
          ],
          
          if (suggestions.isNotEmpty) ...[
            Text(
              '💡 Sugerencias Adicionales',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
            ).animate().fadeIn(delay: 500.ms),
            const SizedBox(height: 12),
            ...suggestions.asMap().entries.map((entry) {
              final index = entry.key;
              final suggestion = entry.value;
              return _buildSuggestionCard(suggestion.toString(), index)
                  .animate(delay: Duration(milliseconds: 600 + (index * 100)))
                  .fadeIn()
                  .slideX(begin: 0.2);
            }).toList(),
          ],
        ],
      ),
    );
  }

  Widget _buildScoreCard(int score) {
    final color = score >= 80
        ? Colors.green
        : score >= 60
            ? Colors.orange
            : Colors.red;
    
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              'Puntuación del CV',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 150,
              height: 150,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 150,
                    height: 150,
                    child: CircularProgressIndicator(
                      value: score / 100,
                      strokeWidth: 12,
                      backgroundColor: Colors.grey.shade300,
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                  Text(
                    '$score',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              score >= 80
                  ? '¡Excelente CV!'
                  : score >= 60
                      ? 'Buen CV con margen de mejora'
                      : 'CV necesita optimización',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImprovementCard(String improvement, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade100,
          child: Icon(Icons.check, color: Colors.green.shade700),
        ),
        title: Text(improvement),
        trailing: const Icon(Icons.auto_awesome, color: Colors.amber),
      ),
    );
  }

  Widget _buildSuggestionCard(String suggestion, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue.shade100,
          child: Icon(Icons.lightbulb, color: Colors.blue.shade700),
        ),
        title: Text(suggestion),
        trailing: IconButton(
          icon: const Icon(Icons.add_circle, color: Colors.blue),
          onPressed: () {
            ref.read(cvReviewProvider.notifier).applySuggestion(
              widget.cvText,
              suggestion,
            );
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Sugerencia aplicada: ${suggestion.substring(0, 30)}...'),
                backgroundColor: Colors.blue,
                action: SnackBarAction(
                  label: 'Ver',
                  textColor: Colors.white,
                  onPressed: () {},
                ),
              ),
            );
          },
          tooltip: 'Aplicar sugerencia',
        ),
      ),
    );
  }
}
