// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:alokpath/features/audio/domain/ayah_audio_cache.dart';
import 'package:alokpath/features/audio/domain/ayah_numbering.dart';
import 'package:alokpath/features/audio/domain/ayah_player.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/l10n/audio_strings.dart';

enum AudioPhase { idle, loading, playing, error }

/// নিজে নিজে জমা রাখার সীমা। এর বেশি হলে শোনা আয়াত আর নিজে জমা হয় না।
const int kAutoCacheLimitBytes = 300 * 1024 * 1024;

/// কোন আয়াত বাজছে তার হিসাব রাখে। একটি আয়াত বা একটানা কয়েকটি আয়াত বাজাতে পারে।
/// ফোনে জমা থাকলে সেখান থেকে বাজায়; না থাকলে ইন্টারনেট থেকে বাজিয়ে জমা রাখে।
class AyahAudioController extends ChangeNotifier {
  AyahAudioController({
    required AyahPlayer player,
    required Future<List<Chapter>> Function() chapters,
    AyahAudioCache? cache,
  })  : _player = player,
        _chapters = chapters,
        _cache = cache ?? MemoryAyahAudioCache() {
    _sub = _player.events.listen(_onEvent);
  }

  final AyahPlayer _player;
  final Future<List<Chapter>> Function() _chapters;
  final AyahAudioCache _cache;
  StreamSubscription<AyahPlayerEvent>? _sub;
  AyahNumbering? _numbering;

  List<String> _queue = const <String>[];
  int _index = 0;
  int _token = 0;
  AudioPhase _phase = AudioPhase.idle;
  String? _errorText;
  String? _errorDetail;
  int _errorSerial = 0;
  bool _disposed = false;

  bool get available => _player.available;
  AudioPhase get phase => _phase;

  /// ফোনে জমা অডিওর ভাণ্ডার।
  AyahAudioCache get cache => _cache;

  /// লোড হচ্ছে বা বাজছে।
  bool get isActive => _phase == AudioPhase.loading || _phase == AudioPhase.playing;

  /// এই মুহূর্তে যে আয়াত লোড হচ্ছে বা বাজছে ("সূরা:আয়াত"); না থাকলে null।
  String? get currentKey =>
      isActive && _index < _queue.length ? _queue[_index] : null;

  /// চালু থাকা তালিকায় কয়টি আয়াত (চালু না থাকলে ০)।
  int get queueLength => isActive ? _queue.length : 0;

  String? get errorText => _errorText;

  /// অস্থায়ী নির্ণয়: ব্যর্থতার আসল কারণের ছোট বিবরণ (না থাকলে null)।
  String? get errorDetail => _errorDetail;

  /// প্রতিবার ত্রুটি হলে বাড়ে, যাতে পর্দা একই ত্রুটি দুবার না দেখায়।
  int get errorSerial => _errorSerial;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<AyahNumbering?> _loadNumbering() async {
    if (_numbering != null) return _numbering;
    try {
      _numbering = AyahNumbering.fromChapters(await _chapters());
    } catch (_) {
      _numbering = null;
    }
    return _numbering;
  }

  /// আয়াত-নম্বরের ছক (সূরা নামানো ইত্যাদির জন্য)।
  Future<AyahNumbering?> loadNumbering() => _loadNumbering();

  /// [keys] পরপর বাজায়, [start] নম্বর থেকে শুরু করে।
  Future<void> playQueue(List<String> keys, {int start = 0}) async {
    if (!_player.available || keys.isEmpty || start < 0 || start >= keys.length) {
      return;
    }
    _queue = List<String>.of(keys);
    _index = start;
    await _playCurrent();
  }

  /// একটি আয়াতের বোতাম: চলছে হলে থামায়, নইলে শুধু ওই আয়াত বাজায়।
  Future<void> toggle(String key) async {
    if (currentKey == key) {
      await stop();
      return;
    }
    await playQueue(<String>[key]);
  }

  Future<String?> _safeLocalPath(int number) async {
    try {
      return await _cache.localPath(number);
    } catch (_) {
      return null;
    }
  }

  /// ফোনে না থাকলে (এবং সীমা পার না হলে) আয়াতটি নামিয়ে জমা রাখে।
  Future<void> _keep(int number, String url) async {
    try {
      if (await _cache.localPath(number) != null) return;
      if (await _cache.sizeBytes() > kAutoCacheLimitBytes) return;
      await _cache.ensure(number, url);
    } catch (_) {
      // জমা না হলেও শোনায় অসুবিধা নেই।
    }
  }

  String _short(Object e) {
    final String s = e.toString().replaceAll('\n', ' ');
    return s.length > 140 ? s.substring(0, 140) : s;
  }

  Future<void> _playCurrent() async {
    final int token = ++_token;
    _phase = AudioPhase.loading;
    _errorText = null;
    _errorDetail = null;
    _notify();

    final AyahNumbering? numbering = await _loadNumbering();
    if (token != _token) return;

    final int? number = numbering?.globalNumber(_queue[_index]);
    if (numbering == null || number == null) {
      _errorDetail = 'key=${_queue[_index]}';
      _fail(AudioStrings.unavailable);
      return;
    }

    final String url = ayahAudioUrl(number: number);
    final String? local = await _safeLocalPath(number);
    if (token != _token) return;

    bool started = false;
    if (local != null) {
      try {
        await _player.play(local);
        started = true;
      } catch (_) {
        started = false; // ফোনের ফাইল নষ্ট হলে ইন্টারনেট থেকে চেষ্টা।
      }
      if (token != _token) return;
    }

    if (!started) {
      try {
        await _player.play(url);
      } catch (e) {
        if (token == _token) {
          _errorDetail = 'n=$number ${_short(e)}';
          _fail(AudioStrings.failed);
        }
        return;
      }
      if (token != _token) return;
      unawaited(_keep(number, url));
    }

    // পরের আয়াত আগেই নামিয়ে রাখি, যাতে একটানা শোনায় ফাঁক না থাকে।
    if (_index + 1 < _queue.length) {
      final int? nextNumber = numbering.globalNumber(_queue[_index + 1]);
      if (nextNumber != null) {
        unawaited(_keep(nextNumber, ayahAudioUrl(number: nextNumber)));
      }
    }
  }

  void _onEvent(AyahPlayerEvent e) {
    if (!isActive) return;
    if (e == AyahPlayerEvent.loading) {
      if (_phase != AudioPhase.loading) {
        _phase = AudioPhase.loading;
        _notify();
      }
    } else if (e == AyahPlayerEvent.playing) {
      if (_phase != AudioPhase.playing) {
        _phase = AudioPhase.playing;
        _notify();
      }
    } else {
      _advance();
    }
  }

  void _advance() {
    if (_index + 1 < _queue.length) {
      _index++;
      unawaited(_playCurrent());
    } else {
      _token++;
      _phase = AudioPhase.idle;
      _queue = const <String>[];
      _index = 0;
      _notify();
    }
  }

  void _fail(String text) {
    _token++;
    _phase = AudioPhase.error;
    _errorText = text;
    _errorSerial++;
    _queue = const <String>[];
    _index = 0;
    _notify();
    unawaited(_player.stop().catchError((Object _) {}));
  }

  Future<void> stop() async {
    _token++;
    final bool changed = _phase != AudioPhase.idle;
    _phase = AudioPhase.idle;
    _queue = const <String>[];
    _index = 0;
    if (changed) _notify();
    try {
      await _player.stop();
    } catch (_) {
      // থামাতে না পারলেও অ্যাপ চলে।
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _sub?.cancel();
    _player.dispose();
    super.dispose();
  }
}