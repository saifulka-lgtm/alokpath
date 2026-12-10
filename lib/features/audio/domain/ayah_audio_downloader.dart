import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:alokpath/features/audio/domain/ayah_audio_cache.dart';
import 'package:alokpath/features/audio/domain/ayah_numbering.dart';
import 'package:alokpath/features/audio/domain/network_gate.dart';

enum DownloadPhase { idle, running, done, failed }

/// একটি সূরার সব আয়াতের অডিও ফোনে নামায়। একসাথে একটি সূরাই।
class AyahAudioDownloader extends ChangeNotifier {
  AyahAudioDownloader({
    required this.cache,
    required this.numbering,
    this.gate,
    this.wifiOnlyStore,
  });

  final AyahAudioCache cache;
  final Future<AyahNumbering?> Function() numbering;

  /// দুটোই থাকলে "শুধু ওয়াইফাইতে" নিয়ম খাটে। না থাকলে সবসময় নামে।
  final NetworkGate? gate;
  final WifiOnlyStore? wifiOnlyStore;

  DownloadPhase _phase = DownloadPhase.idle;
  String? _activeId;
  int _total = 0;
  int _done = 0;
  int _failed = 0;
  bool _cancel = false;
  bool _disposed = false;
  bool _blocked = false;

  DownloadPhase get phase => _phase;
  bool get running => _phase == DownloadPhase.running;

  /// সবশেষ চেষ্টা থেমেছে কারণ ফোন ওয়াইফাইতে ছিল না।
  bool get blocked => _blocked;

  /// "শুধু ওয়াইফাইতে নামান" এখন চালু কি না (সুইচ না থাকলে বন্ধ)।
  Future<bool> loadWifiOnly() async {
    final WifiOnlyStore? s = wifiOnlyStore;
    if (s == null) return false;
    try {
      return await s.load();
    } catch (_) {
      return true;
    }
  }

  Future<void> saveWifiOnly(bool value) async {
    final WifiOnlyStore? s = wifiOnlyStore;
    if (s == null) return;
    try {
      await s.save(value);
    } catch (_) {}
  }

  /// মোবাইল ডেটায় থাকলে এবং সুইচ চালু থাকলে false। চেক করা না গেলে নামতে দেয়।
  Future<bool> _networkAllowed() async {
    final NetworkGate? g = gate;
    if (g == null || !await loadWifiOnly()) return true;
    try {
      return await g.isUnmetered();
    } catch (_) {
      return true;
    }
  }

  /// যে সূরা নামছে বা সবশেষ নেমেছে।
  String? get activeId => _activeId;
  int get total => _total;
  int get done => _done;
  int get failed => _failed;
  int get processed => _done + _failed;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  /// [keys]-এর মধ্যে কয়টি আয়াতের অডিও ফোনে আছে।
  Future<int> cachedCount(List<String> keys) async {
    final AyahNumbering? n = await numbering();
    if (n == null) return 0;
    int count = 0;
    for (final String k in keys) {
      final int? g = n.globalNumber(k);
      if (g != null && await cache.localPath(g) != null) count++;
    }
    return count;
  }

  /// [keys]-এর সব আয়াত নামায়। ফোনে যেগুলো আছে সেগুলো আবার নামায় না।
  Future<void> downloadSurah(String id, List<String> keys) async {
    if (running || keys.isEmpty) return;
    _activeId = id;
    _total = keys.length;
    _done = 0;
    _failed = 0;
    _cancel = false;
    _blocked = false;
    _phase = DownloadPhase.running;
    _notify();

    if (!await _networkAllowed()) {
      _blocked = true;
      _failed = _total;
      _phase = DownloadPhase.failed;
      _notify();
      return;
    }

    final AyahNumbering? n = await numbering();
    if (n == null) {
      _failed = _total;
      _phase = DownloadPhase.failed;
      _notify();
      return;
    }

    int next = 0;
    Future<void> worker() async {
      while (!_cancel) {
        final int i = next++;
        if (i >= keys.length) return;
        final int? number = n.globalNumber(keys[i]);
        bool ok = false;
        if (number != null) {
          try {
            ok = await cache.ensure(number, ayahAudioUrl(number: number));
          } catch (_) {
            ok = false;
          }
        }
        if (ok) {
          _done++;
        } else {
          _failed++;
        }
        _notify();
      }
    }

    await Future.wait(<Future<void>>[worker(), worker()]);

    if (_cancel) {
      _phase = DownloadPhase.idle;
    } else {
      _phase = _failed == 0 ? DownloadPhase.done : DownloadPhase.failed;
    }
    _notify();
  }

  void cancel() {
    if (running) _cancel = true;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}