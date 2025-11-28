import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:math';

class VoiceService {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();
  
  bool _isListening = false;
  bool _speechEnabled = false;
  double _soundLevel = 0.0;
  
  final List<String> _waitingPhrases = [
    "Let me think about that...",
    "Processing your request...",
    "Just a moment...",
    "Give me a second to think...",
    "Working on it...",
    "Let me process that information...",
  ];
  
  final List<String> _responseReadyPhrases = [
    "I've got your answer. Here it is:",
    "Alright, here's what I found:",
    "Here's the response:",
    "Got it! Here's what I came up with:",
  ];

  bool get isListening => _isListening;
  double get soundLevel => _soundLevel;
  bool get speechEnabled => _speechEnabled;

  VoiceService() {
    _initTts();
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
  }

  Future<bool> requestMicrophonePermission() async {
    var status = await Permission.microphone.status;
    if (!status.isGranted) {
      status = await Permission.microphone.request();
    }
    return status.isGranted;
  }

  Future<bool> initializeSpeech() async {
    try {
      bool hasPermission = await requestMicrophonePermission();
      if (!hasPermission) {
        print('Microphone permission denied');
        return false;
      }

      _speechEnabled = await _speech.initialize(
        onError: (error) {
          print('Speech recognition error: $error');
          _isListening = false;
        },
        onStatus: (status) {
          print('Speech recognition status: $status');
          if (status == 'notListening') {
            _isListening = false;
            _soundLevel = 0.0;
          }
        },
      );
      
      return _speechEnabled;
    } catch (e) {
      print('Error initializing speech: $e');
      return false;
    }
  }

  Future<void> startListening({
    required Function(String) onResult,
    required Function(double) onSoundLevel,
  }) async {
    if (!_speechEnabled) {
      bool initialized = await initializeSpeech();
      if (!initialized) return;
    }

    _isListening = true;
    
    await _speech.listen(
      onResult: (result) {
        onResult(result.recognizedWords);
      },
      onSoundLevelChange: (level) {
        _soundLevel = level;
        onSoundLevel(level);
      },
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      partialResults: true,
      cancelOnError: true,
      listenMode: stt.ListenMode.confirmation,
    );
  }

  Future<void> stopListening() async {
    _isListening = false;
    _soundLevel = 0.0;
    await _speech.stop();
  }

  Future<void> cancelListening() async {
    _isListening = false;
    _soundLevel = 0.0;
    await _speech.cancel();
  }

  Future<void> speakWaitingPhrase() async {
    final random = Random();
    final phrase = _waitingPhrases[random.nextInt(_waitingPhrases.length)];
    await speak(phrase);
  }

  Future<void> speakResponseReady() async {
    final random = Random();
    final phrase = _responseReadyPhrases[random.nextInt(_responseReadyPhrases.length)];
    await speak(phrase);
  }

  Future<void> speak(String text) async {
    // Clean up markdown and special characters
    String cleanText = _cleanTextForSpeech(text);
    await _flutterTts.speak(cleanText);
  }

  String _cleanTextForSpeech(String text) {
    // Remove markdown formatting
    String cleaned = text
        .replaceAll(RegExp(r'\*\*'), '') // Bold
        .replaceAll(RegExp(r'\*'), '') // Italic
        .replaceAll(RegExp(r'__'), '') // Bold
        .replaceAll(RegExp(r'_'), '') // Italic
        .replaceAll(RegExp(r'~~'), '') // Strikethrough
        .replaceAll(RegExp(r'`'), '') // Code
        .replaceAll(RegExp(r'#{1,6}\s'), '') // Headers
        .replaceAll(RegExp(r'\[([^\]]+)\]\([^\)]+\)'), r'$1') // Links
        .replaceAll(RegExp(r'!\[([^\]]*)\]\([^\)]+\)'), r'$1') // Images
        .replaceAll(RegExp(r'\n+'), ' ') // Multiple newlines
        .replaceAll(RegExp(r'\s+'), ' '); // Multiple spaces
    
    return cleaned.trim();
  }

  Future<void> stop() async {
    await _flutterTts.stop();
  }

  Future<void> pause() async {
    await _flutterTts.pause();
  }

  void dispose() {
    _speech.cancel();
    _flutterTts.stop();
  }
}
