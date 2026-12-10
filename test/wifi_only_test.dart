import 'package:flutter_test/flutter_test.dart';

import 'package:alokpath/features/audio/domain/ayah_audio_cache.dart';
import 'package:alokpath/features/audio/domain/ayah_audio_downloader.dart';
import 'package:alokpath/features/audio/domain/ayah_numbering.dart';
import 'package:alokpath/features/audio/domain/network_gate.dart';

class _Gate implements NetworkGate {
  _Gate(this.unmetered, {this.throws = false});

  final bool unmetered;
  final bool throws;

  @override
  Future<bool> isUnmetered() async {
    if (throws) throw StateError('নেই');
    return unmetered;
  }
}

AyahAudioDownloader _make({
  required MemoryAyahAudioCache cache,
  NetworkGate? gate,
  WifiOnlyStore? store,
}) {
  return AyahAudioDownloader(
    cache: cache,
    numbering: () async => AyahNumbering.fromCounts(<int>[
      7, 286, 200, 176, 120, 165, 206, 75, 129, 109, 123, 111, 43, 52, 99, 128, 111,
      110, 98, 135, 112, 78, 118, 64, 77, 227, 93, 88, 69, 60, 34, 30, 73, 54, 45,
      83, 182, 88, 75, 85, 54, 53, 89, 59, 37, 35, 38, 29, 18, 45, 60, 49, 62, 55,
      78, 96, 29, 22, 24, 13, 14, 11, 11, 18, 12, 12, 30, 52, 52, 44, 28, 28, 20,
      56, 40, 31, 50, 40, 46, 42, 29, 19, 36, 25, 22, 17, 19, 26, 30, 20, 15, 21,
      11, 8, 8, 19, 5, 8, 8, 11, 11, 8, 3, 9, 5, 4, 7, 3, 6, 3, 5, 4, 5, 6,
    ]),
    gate: gate,
    wifiOnlyStore: store,
  );
}

Future<bool> _ok(int n, String u) async => true;

void main() {
  test('ওয়াইফাই নেই ও সুইচ চালু: নামে না, blocked হয়', () async {
    final MemoryAyahAudioCache cache = MemoryAyahAudioCache(fetcher: _ok);
    final AyahAudioDownloader d = _make(
      cache: cache,
      gate: _Gate(false),
      store: MemoryWifiOnlyStore(),
    );

    await d.downloadSurah('1', <String>['1:1', '1:2']);

    expect(d.blocked, isTrue);
    expect(d.phase, DownloadPhase.failed);
    expect(cache.fetched, isEmpty);
  });

  test('ওয়াইফাই আছে: সুইচ চালু থাকলেও নামে', () async {
    final MemoryAyahAudioCache cache = MemoryAyahAudioCache(fetcher: _ok);
    final AyahAudioDownloader d = _make(
      cache: cache,
      gate: _Gate(true),
      store: MemoryWifiOnlyStore(),
    );

    await d.downloadSurah('1', <String>['1:1', '1:2']);

    expect(d.blocked, isFalse);
    expect(d.phase, DownloadPhase.done);
    expect(cache.fetched.length, 2);
  });

  test('সুইচ বন্ধ: মোবাইল ডেটাতেও নামে', () async {
    final MemoryAyahAudioCache cache = MemoryAyahAudioCache(fetcher: _ok);
    final AyahAudioDownloader d = _make(
      cache: cache,
      gate: _Gate(false),
      store: MemoryWifiOnlyStore(initial: false),
    );

    await d.downloadSurah('1', <String>['1:1']);

    expect(d.blocked, isFalse);
    expect(d.phase, DownloadPhase.done);
  });

  test('নেট-পরীক্ষা ভেঙে গেলে নামতে দেয় (আটকে রাখে না)', () async {
    final MemoryAyahAudioCache cache = MemoryAyahAudioCache(fetcher: _ok);
    final AyahAudioDownloader d = _make(
      cache: cache,
      gate: _Gate(false, throws: true),
      store: MemoryWifiOnlyStore(),
    );

    await d.downloadSurah('1', <String>['1:1']);

    expect(d.phase, DownloadPhase.done);
  });

  test('সুইচ-পছন্দ সংরক্ষিত হয়', () async {
    final AyahAudioDownloader d = _make(
      cache: MemoryAyahAudioCache(),
      gate: _Gate(true),
      store: MemoryWifiOnlyStore(),
    );

    expect(await d.loadWifiOnly(), isTrue);
    await d.saveWifiOnly(false);
    expect(await d.loadWifiOnly(), isFalse);
  });
}
