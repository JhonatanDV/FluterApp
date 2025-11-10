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

  Future<String?> listenForSpeech() async {
    if (!_speechToText.isAvailable) {
      return null;
    }

    String recognizedText = '';
    bool hasFinalResult = false;

    await _speechToText.listen(
      onResult: (result) {
        recognizedText = result.recognizedWords;
        if (result.finalResult) {
          hasFinalResult = true;
        }
      },
      listenFor: const Duration(seconds: 10),
      pauseFor: const Duration(seconds: 2), // Reduced pause time
      partialResults: true,
      localeId: 'es_ES', // Changed to Spanish
    );

    // Wait for either final result or timeout
    final completer = Completer<void>();
    Timer? timeoutTimer;

    void checkCompletion() {
      if (hasFinalResult || !_speechToText.isListening) {
        completer.complete();
        timeoutTimer?.cancel();
      }
    }

    // Check every 500ms for completion
    Timer.periodic(const Duration(milliseconds: 500), (timer) {
      checkCompletion();
      if (completer.isCompleted) {
        timer.cancel();
      }
    });

    // Timeout after 10 seconds
    timeoutTimer = Timer(const Duration(seconds: 10), () {
      completer.complete();
    });

    await completer.future;
    await _speechToText.stop();

    return recognizedText.isNotEmpty ? recognizedText : null;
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
