// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:alokpath/features/audio/domain/meaning_speaker.dart';
import 'package:alokpath/l10n/meaning_strings.dart';

/// "অর্থ শুনুন" সুইচ চালু আছে কি না, তা মনে রাখার চুক্তি।
abstract class MeaningPrefsStore {
  Future<bool> load();
  Future<void> save(bool enabled);
}

/// শুধু মেমরিতে রাখা (ডিফল্ট ও টেস্টের জন্য)।
class MemoryMeaningPrefsStore implements MeaningPrefsStore {
  bool _value = false;

  @override
  Future<bool> load() async => _value;

  @override
  Future<void> save(bool enabled) async {
    _value = enabled;
  }
}

/// কোন আয়াতের অর্থ এখন পড়ে শোনানো হচ্ছে তার হিসাব রাখে।
/// ফিচারটি ডিফল্টে বন্ধ; সেটিংসে চালু করলে এবং ফোনে বাংলা কণ্ঠ থাকলে তবেই বোতাম দেখা যায়।
class MeaningController extends ChangeNotifier {
  MeaningController({
    required MeaningSpeaker speaker,
    MeaningPrefsStore? prefs,
  })  : _speaker = speaker,
        _prefs = prefs ?? MemoryMeaningPrefsStore() {
    _sub = _speaker.finished.listen((_) => _onFinished());
  }

  final MeaningSpeaker _speaker;
  final MeaningPrefsStore _prefs;
  StreamSubscription<void>? _sub;

  bool _enabled = false;
  bool? _voiceOk;
  String? _currentKey;
  int _token = 0;
  String? _errorText;
  int _errorSerial = 0;
  bool _disposed = false;

  /// ফোনে পড়ে শোনানোর ব্যবস্থা আছে কি না।
  bool get available => _speaker.available;

  /// ব্যবহারকারী সেটিংসে সুইচ চালু করেছেন কি না।
  bool get enabled => _enabled;

  /// ফোনে বাংলা কণ্ঠ আছে কি না; এখনো দেখা না হলে null।
  bool? get voiceOk => _voiceOk;

  /// আয়াতের পাশে বোতাম দেখানো হবে কি না।
  bool get visible => available && _enabled && _voiceOk != false;

  /// যে আয়াতের অর্থ এখন পড়া হচ্ছে ("সূরা:আয়াত"); না থাকলে null।
  String? get currentKey => _currentKey;

  String? get errorText => _errorText;

  /// প্রতিবার ত্রুটি হলে বাড়ে, যাতে পর্দা একই ত্রুটি দুবার না দেখায়।
  int get errorSerial => _errorSerial;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  /// অ্যাপ চালুর সময় সুইচের পছন্দ পড়ে।
  Future<void> load() async {
    try {
      _enabled = await _prefs.load();
    } catch (_) {
      _enabled = false;
    }
    if (_enabled) {
      await checkVoice();
    } else {
      _notify();
    }
  }

  Future<void> setEnabled(bool value) async {
    _enabled = value;
    if (!value) await stop();
    _notify();
    try {
      await _prefs.save(value);
    } catch (_) {
      // সংরক্ষণ না হলেও এবারের মতো চলবে।
    }
    if (value) await checkVoice();
  }

  /// ফোনে বাংলা কণ্ঠ আছে কি না দেখে নেয়।
  Future<void> checkVoice() async {
    if (!_speaker.available) {
      _voiceOk = false;
    } else {
      try {
        _voiceOk = await _speaker.hasVoice();
      } catch (_) {
        _voiceOk = false;
      }
    }
    _notify();
  }

  /// একই আয়াতে আবার চাপলে থামে; অন্য আয়াতে চাপলে সেটি পড়া শুরু হয়।
  Future<void> toggle(String key, String text) async {
    if (!_speaker.available || text.trim().isEmpty) return;
    if (_currentKey == key) {
      await stop();
      return;
    }

    final int token = ++_token;
    _currentKey = key;
    _errorText = null;
    _notify();

    MeaningSpeakResult result;
    try {
      result = await _speaker.speak(text);
    } catch (_) {
      result = MeaningSpeakResult.error;
    }
    if (token != _token) return;

    if (result == MeaningSpeakResult.noVoice) {
      _voiceOk = false;
      _fail(MeaningStrings.noVoice);
    } else if (result == MeaningSpeakResult.error) {
      _fail(MeaningStrings.failed);
    }
  }

  void _onFinished() {
    if (_currentKey == null) return;
    _token++;
    _currentKey = null;
    _notify();
  }

  void _fail(String text) {
    _token++;
    _currentKey = null;
    _errorText = text;
    _errorSerial++;
    _notify();
  }

  Future<void> stop() async {
    _token++;
    final bool changed = _currentKey != null;
    _currentKey = null;
    if (changed) _notify();
    try {
      await _speaker.stop();
    } catch (_) {
      // থামাতে না পারলেও অ্যাপ চলে।
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _sub?.cancel();
    _speaker.dispose();
    super.dispose();
  }
}