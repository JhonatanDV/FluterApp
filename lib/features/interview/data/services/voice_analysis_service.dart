import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';

class VoiceAnalysisService {
  static const double _minSpeechRate = 2.0;
  static const double _maxSpeechRate = 4.0;
  static const double _optimalSpeechRate = 3.0;
  
  static const double _minPauseDuration = 0.3;
  static const double _maxPauseDuration = 2.0;
  static const double _optimalPauseDuration = 0.8;

  Map<String, dynamic> analyzeVoiceConfidence({
    required String transcribedText,
    required Duration recordingDuration,
    int? wordCount,
    List<double>? pauseDurations,
    double? averageVolume,
  }) {
    final actualWordCount = wordCount ?? _estimateWordCount(transcribedText);
    final durationSeconds = recordingDuration.inSeconds;
    
    if (durationSeconds == 0 || actualWordCount == 0) {
      return _getDefaultAnalysis(low: true);
    }

    final speechRate = actualWordCount / durationSeconds;
    
    final fillerWords = _countFillerWords(transcribedText);
    final fillerRatio = fillerWords / actualWordCount;
    
    final averagePause = pauseDurations != null && pauseDurations.isNotEmpty
        ? pauseDurations.reduce((a, b) => a + b) / pauseDurations.length
        : _optimalPauseDuration;
    
    final speechRateScore = _calculateSpeechRateScore(speechRate);
    final pauseScore = _calculatePauseScore(averagePause);
    final clarityScore = _calculateClarityScore(fillerRatio);
    final volumeScore = averageVolume != null 
        ? _calculateVolumeScore(averageVolume) 
        : 75.0;

    final confidenceScore = (
      speechRateScore * 0.25 +
      pauseScore * 0.25 +
      clarityScore * 0.30 +
      volumeScore * 0.20
    ).clamp(0.0, 100.0);

    final presenceScore = _calculatePresenceScore(
      speechRate: speechRate,
      fillerRatio: fillerRatio,
      averagePause: averagePause,
      volume: averageVolume ?? 0.7,
    );

    return {
      'confidenceScore': confidenceScore.round(),
      'presenceScore': presenceScore.round(),
      'speechRate': speechRate.toStringAsFixed(1),
      'speechRateScore': speechRateScore.round(),
      'averagePause': averagePause.toStringAsFixed(2),
      'pauseScore': pauseScore.round(),
      'clarityScore': clarityScore.round(),
      'volumeScore': volumeScore.round(),
      'fillerWordsCount': fillerWords,
      'totalWords': actualWordCount,
      'analysis': _generateAnalysis(
        confidenceScore: confidenceScore,
        speechRate: speechRate,
        fillerRatio: fillerRatio,
        averagePause: averagePause,
      ),
      'suggestions': _generateSuggestions(
        speechRateScore: speechRateScore,
        pauseScore: pauseScore,
        clarityScore: clarityScore,
        volumeScore: volumeScore,
      ),
    };
  }

  int _estimateWordCount(String text) {
    if (text.trim().isEmpty) return 0;
    return text.trim().split(RegExp(r'\s+')).length;
  }

  int _countFillerWords(String text) {
    final fillers = [
      'um', 'uh', 'like', 'you know', 'sort of', 'kind of',
      'eh', 'ah', 'so', 'well', 'actually', 'basically',
      'este', 'pues', 'bueno', 'entonces', 'o sea', 'mmm',
    ];
    
    final lowerText = text.toLowerCase();
    int count = 0;
    
    for (final filler in fillers) {
      count += RegExp('\\b$filler\\b').allMatches(lowerText).length;
    }
    
    return count;
  }

  double _calculateSpeechRateScore(double rate) {
    if (rate < _minSpeechRate) {
      return (rate / _minSpeechRate) * 50;
    } else if (rate > _maxSpeechRate) {
      return 100 - ((rate - _maxSpeechRate) / _maxSpeechRate * 50).clamp(0, 50);
    } else {
      final deviation = (rate - _optimalSpeechRate).abs();
      return 100 - (deviation / _optimalSpeechRate * 20);
    }
  }

  double _calculatePauseScore(double averagePause) {
    if (averagePause < _minPauseDuration) {
      return 60 + (averagePause / _minPauseDuration * 20);
    } else if (averagePause > _maxPauseDuration) {
      return max(40, 100 - ((averagePause - _maxPauseDuration) * 20));
    } else {
      final deviation = (averagePause - _optimalPauseDuration).abs();
      return 100 - (deviation / _optimalPauseDuration * 15);
    }
  }

  double _calculateClarityScore(double fillerRatio) {
    if (fillerRatio <= 0.02) {
      return 100;
    } else if (fillerRatio <= 0.05) {
      return 100 - (fillerRatio / 0.05 * 20);
    } else if (fillerRatio <= 0.10) {
      return 80 - ((fillerRatio - 0.05) / 0.05 * 30);
    } else {
      return max(30, 50 - ((fillerRatio - 0.10) * 100));
    }
  }

  double _calculateVolumeScore(double volume) {
    if (volume < 0.3) {
      return 50 + (volume / 0.3 * 20);
    } else if (volume > 0.9) {
      return 90 - ((volume - 0.9) / 0.1 * 20);
    } else {
      return 100 - ((0.6 - volume).abs() / 0.3 * 10);
    }
  }

  double _calculatePresenceScore({
    required double speechRate,
    required double fillerRatio,
    required double averagePause,
    required double volume,
  }) {
    double score = 50;

    if (speechRate >= _minSpeechRate && speechRate <= _maxSpeechRate) {
      score += 15;
    }

    if (fillerRatio < 0.05) {
      score += 15;
    }

    if (averagePause >= _minPauseDuration && averagePause <= _maxPauseDuration) {
      score += 10;
    }

    if (volume >= 0.4 && volume <= 0.8) {
      score += 10;
    }

    return score.clamp(0.0, 100.0);
  }

  String _generateAnalysis({
    required double confidenceScore,
    required double speechRate,
    required double fillerRatio,
    required double averagePause,
  }) {
    final buffer = StringBuffer();

    if (confidenceScore >= 80) {
      buffer.write('Excelente presentación con alto nivel de confianza. ');
    } else if (confidenceScore >= 65) {
      buffer.write('Buena presentación con nivel de confianza sólido. ');
    } else if (confidenceScore >= 50) {
      buffer.write('Presentación aceptable con margen de mejora. ');
    } else {
      buffer.write('Presentación que requiere práctica para mejorar la confianza. ');
    }

    if (speechRate < _minSpeechRate) {
      buffer.write('El ritmo de habla es lento, considera acelerar ligeramente. ');
    } else if (speechRate > _maxSpeechRate) {
      buffer.write('Hablas muy rápido, intenta reducir la velocidad para mayor claridad. ');
    } else {
      buffer.write('Tu ritmo de habla es apropiado. ');
    }

    if (fillerRatio > 0.10) {
      buffer.write('Se detectaron muchas muletillas, trabaja en reducirlas. ');
    } else if (fillerRatio > 0.05) {
      buffer.write('Uso moderado de muletillas, consciente de ellas te ayudará a reducirlas. ');
    } else {
      buffer.write('Excelente claridad con pocas muletillas. ');
    }

    if (averagePause < _minPauseDuration) {
      buffer.write('Pocas pausas detectadas, considera hacer pausas estratégicas. ');
    } else if (averagePause > _maxPauseDuration) {
      buffer.write('Las pausas son largas, intenta acortarlas para mantener el flujo. ');
    } else {
      buffer.write('Las pausas son naturales y efectivas. ');
    }

    return buffer.toString().trim();
  }

  List<String> _generateSuggestions({
    required double speechRateScore,
    required double pauseScore,
    required double clarityScore,
    required double volumeScore,
  }) {
    final suggestions = <String>[];

    if (speechRateScore < 70) {
      suggestions.add('Practica con un metrónomo o temporizador para mejorar tu ritmo de habla');
    }

    if (pauseScore < 70) {
      suggestions.add('Incorpora pausas naturales después de ideas clave para dar énfasis');
    }

    if (clarityScore < 70) {
      suggestions.add('Reduce las muletillas practicando respuestas estructuradas con anticipación');
    }

    if (volumeScore < 70) {
      suggestions.add('Ajusta el volumen de tu voz para proyectar mayor confianza');
    }

    if (suggestions.isEmpty) {
      suggestions.addAll([
        'Mantén el contacto visual (si es en video) para proyectar seguridad',
        'Practica la técnica STAR (Situación, Tarea, Acción, Resultado) para estructurar respuestas',
        'Grábate practicando para identificar áreas de mejora',
      ]);
    }

    return suggestions;
  }

  Map<String, dynamic> _getDefaultAnalysis({bool low = false}) {
    if (low) {
      return {
        'confidenceScore': 30,
        'presenceScore': 35,
        'speechRate': '0.0',
        'speechRateScore': 30,
        'averagePause': '0.00',
        'pauseScore': 40,
        'clarityScore': 35,
        'volumeScore': 40,
        'fillerWordsCount': 0,
        'totalWords': 0,
        'analysis': 'No se pudo analizar la respuesta. Asegúrate de hablar claramente y que el micrófono funcione correctamente.',
        'suggestions': [
          'Verifica que el micrófono esté activado',
          'Habla con claridad y volumen adecuado',
          'Intenta responder de forma más extensa',
        ],
      };
    }

    return {
      'confidenceScore': 70,
      'presenceScore': 65,
      'speechRate': '3.0',
      'speechRateScore': 75,
      'averagePause': '0.80',
      'pauseScore': 75,
      'clarityScore': 70,
      'volumeScore': 70,
      'fillerWordsCount': 0,
      'totalWords': 0,
      'analysis': 'Análisis basado en datos limitados.',
      'suggestions': [
        'Proporciona respuestas más detalladas para un mejor análisis',
        'Practica respondiendo en voz alta',
      ],
    };
  }

  Map<String, dynamic> analyzeLiveRecording({
    required double currentVolume,
    required Duration elapsed,
    int wordsSoFar = 0,
  }) {
    final isActive = currentVolume > 0.1;
    final isTooQuiet = currentVolume < 0.2 && isActive;
    final isTooLoud = currentVolume > 0.9;

    return {
      'isActive': isActive,
      'isTooQuiet': isTooQuiet,
      'isTooLoud': isTooLoud,
      'currentRate': wordsSoFar > 0 && elapsed.inSeconds > 0
          ? (wordsSoFar / elapsed.inSeconds).toStringAsFixed(1)
          : '0.0',
      'feedback': isActive
          ? (isTooQuiet
              ? 'Habla más fuerte'
              : isTooLoud
                  ? 'Reduce el volumen'
                  : 'Volumen adecuado')
          : 'Esperando tu voz...',
    };
  }
}
