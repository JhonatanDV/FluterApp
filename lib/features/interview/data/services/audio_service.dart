import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class AudioService {
  final stt.SpeechToText _speechToText = stt.SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();

  bool _isListening = false;
  bool _isSpeaking = false;

  bool get isListening => _isListening;
  bool get isSpeaking => _isSpeaking;

  Future<bool> initialize() async {
    // Request microphone permission
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      return false;
    }

    // Initialize speech to text
    final speechAvailable = await _speechToText.initialize(
      onStatus: (status) {
        _isListening = status == 'listening';
      },
      onError: (error) {
        _isListening = false;
      },
    );

    // Initialize text to speech
    await _flutterTts.setLanguage("es-ES"); // Changed to Spanish
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);

    return speechAvailable;
  }

  Future<String?> listenForSpeech({
    Duration? listenDuration,
    Duration? pauseDuration,
  }) async {
    if (!_speechToText.isAvailable) {
      return null;
    }

    String recognizedText = '';
    bool hasFinalResult = false;

    final actualListenDuration = listenDuration ?? const Duration(seconds: 30);
    final actualPauseDuration = pauseDuration ?? const Duration(seconds: 5);

    await _speechToText.listen(
      onResult: (result) {
        recognizedText = result.recognizedWords;
        if (result.finalResult) {
          hasFinalResult = true;
        }
      },
      listenFor: actualListenDuration,
      pauseFor: actualPauseDuration,
      partialResults: true,
      localeId: 'es_ES',
      cancelOnError: false,
      listenMode: stt.ListenMode.confirmation,
    );

    final completer = Completer<void>();
    Timer? timeoutTimer;

    void checkCompletion() {
      if (hasFinalResult || !_speechToText.isListening) {
        completer.complete();
        timeoutTimer?.cancel();
      }
    }

    Timer.periodic(const Duration(milliseconds: 500), (timer) {
      checkCompletion();
      if (completer.isCompleted) {
        timer.cancel();
      }
    });

    timeoutTimer = Timer(actualListenDuration + const Duration(seconds: 2), () {
      completer.complete();
    });

    await completer.future;
    await _speechToText.stop();

    return recognizedText.isNotEmpty ? recognizedText : null;
  }
  
  Future<void> startContinuousListening({
    required Function(String) onResult,
    Duration? pauseDuration,
  }) async {
    if (!_speechToText.isAvailable) {
      return;
    }

    _isListening = true;

    await _speechToText.listen(
      onResult: (result) {
        if (result.recognizedWords.isNotEmpty) {
          onResult(result.recognizedWords);
        }
      },
      listenFor: const Duration(minutes: 5),
      pauseFor: pauseDuration ?? const Duration(seconds: 5),
      partialResults: true,
      localeId: 'es_ES',
      cancelOnError: false,
      listenMode: stt.ListenMode.confirmation,
    );
  }

  Future<void> speak(String text) async {
    if (_isSpeaking) {
      await stopSpeaking();
    }

    _isSpeaking = true;

    await _flutterTts.speak(text);

    _flutterTts.setCompletionHandler(() {
      _isSpeaking = false;
    });
  }

  Future<void> stopSpeaking() async {
    await _flutterTts.stop();
    _isSpeaking = false;
  }

  Future<void> stopListening() async {
    await _speechToText.stop();
    _isListening = false;
  }

  void dispose() {
    _speechToText.cancel();
    _flutterTts.stop();
  }
}
