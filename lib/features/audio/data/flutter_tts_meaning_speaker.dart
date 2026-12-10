import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';

import 'package:alokpath/features/audio/domain/meaning_speaker.dart';

/// ফোনের টেক্সট-টু-স্পিচ ইঞ্জিনে বাংলা অনুবাদ পড়ে শোনায়।
class FlutterTtsMeaningSpeaker implements MeaningSpeaker {
  FlutterTtsMeaningSpeaker() {
    _tts.setCompletionHandler(() => _done.add(null));
    _tts.setErrorHandler((dynamic _) => _done.add(null));
  }

  final FlutterTts _tts = FlutterTts();
  final StreamController<void> _done = StreamController<void>.broadcast();
  bool _ready = false;

  @override
  bool get available => true;

  @override
  Stream<void> get finished => _done.stream;

  /// বাংলা কণ্ঠ আছে কি না দেখে ঠিক করে নেয়। না থাকলে false।
  Future<bool> _prepare() async {
    if (_ready) return true;
    for (final String lang in const <String>['bn-BD', 'bn-IN', 'bn']) {
      final dynamic ok = await _tts.isLanguageAvailable(lang);
      if (ok == true || ok == 1) {
        await _tts.setLanguage(lang);
        await _tts.setSpeechRate(0.45);
        _ready = true;
        return true;
      }
    }
    return false;
  }

  @override
  Future<bool> hasVoice() async {
    try {
      return await _prepare();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<MeaningSpeakResult> speak(String text) async {
    try {
      if (!await _prepare()) return MeaningSpeakResult.noVoice;
      await _tts.stop();
      final dynamic r = await _tts.speak(text);
      return (r == 1 || r == true)
          ? MeaningSpeakResult.started
          : MeaningSpeakResult.error;
    } catch (_) {
      return MeaningSpeakResult.error;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {
      // থামাতে না পারলেও অ্যাপ চলে।
    }
  }

  @override
  Future<void> dispose() async {
    await _done.close();
    try {
      await _tts.stop();
    } catch (_) {
      // বন্ধ করার সময় ত্রুটি উপেক্ষা।
    }
  }
}