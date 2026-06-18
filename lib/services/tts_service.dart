import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _tts;
  bool _isDisposed = false;

  TtsService({FlutterTts? flutterTts}) : _tts = flutterTts ?? FlutterTts();

  Future<void> init() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.45);
    await _tts.setPitch(1.05);
    await _tts.setVolume(1.0);
  }

  Future<bool> speak(String text) async {
    if (_isDisposed) return false;

    final completer = _SingleCompletion<bool>();

    _tts.setCompletionHandler(() {
      completer.completeOnce(true);
    });

    _tts.setCancelHandler(() {
      completer.completeOnce(false);
    });

    _tts.setErrorHandler((msg) {
      completer.completeOnce(false);
    });

    try {
      // IMPORTANT:
      // flutter_tts.speak() different platforms par
      // 1, 0 ya null return kar sakta hai.
      // Return value check nahi karenge.
      await _tts.speak(text);
    } catch (_) {
      completer.completeOnce(false);
    }

    return completer.future.timeout(
      const Duration(seconds: 30),
      onTimeout: () => false,
    );
  }

  Future<void> stop() async {
    if (_isDisposed) return;
    await _tts.stop();
  }

  void dispose() {
    _isDisposed = true;
    _tts.stop();
  }
}

class _SingleCompletion<T> {
  final _completer = Completer<T>();
  bool _done = false;

  void completeOnce(T value) {
    if (_done) return;
    _done = true;
    _completer.complete(value);
  }

  Future<T> get future => _completer.future;
}
