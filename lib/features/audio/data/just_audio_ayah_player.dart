import 'dart:async';

import 'package:just_audio/just_audio.dart';

import 'package:alokpath/features/audio/domain/ayah_player.dart';

/// just_audio দিয়ে আসল অডিও বাজায়। উৎস ইন্টারনেট ঠিকানা বা ফোনের ফাইলের পথ।
class JustAudioAyahPlayer implements AyahPlayer {
  JustAudioAyahPlayer() {
    _sub = _player.playerStateStream.listen(_onState);
  }

  final AudioPlayer _player = AudioPlayer();
  final StreamController<AyahPlayerEvent> _events =
      StreamController<AyahPlayerEvent>.broadcast();
  StreamSubscription<PlayerState>? _sub;

  /// true হলে বর্তমান আয়াতটি লোড হয়ে চলার জন্য তৈরি; তখনই "শেষ" সংকেত নেওয়া হয়।
  /// নতুন আয়াত লোডের সময় ও পুরোনো আয়াতের দেরিতে আসা বা দ্বিতীয়বার আসা সংকেত বাদ যায়।
  bool _armed = false;

  @override
  bool get available => true;

  @override
  Stream<AyahPlayerEvent> get events => _events.stream;

  void _onState(PlayerState state) {
    final ProcessingState p = state.processingState;
    if (p == ProcessingState.loading || p == ProcessingState.buffering) {
      _events.add(AyahPlayerEvent.loading);
    } else if (p == ProcessingState.ready) {
      _armed = true;
      if (state.playing) _events.add(AyahPlayerEvent.playing);
    } else if (p == ProcessingState.completed) {
      if (!_armed) return;
      _armed = false;
      _events.add(AyahPlayerEvent.completed);
    }
  }

  @override
  Future<void> play(String url) async {
    _armed = false;
    await _player.stop();
    _armed = false;
    if (url.startsWith('http')) {
      await _player.setUrl(url).timeout(const Duration(seconds: 20));
    } else {
      await _player.setFilePath(url);
    }
    unawaited(_player.play().catchError((Object _) {}));
  }

  @override
  Future<void> stop() {
    _armed = false;
    return _player.stop();
  }

  @override
  Future<void> dispose() async {
    await _sub?.cancel();
    await _events.close();
    await _player.dispose();
  }
}