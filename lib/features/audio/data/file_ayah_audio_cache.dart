import 'dart:async';
import 'dart:io';

import 'package:alokpath/features/audio/domain/ayah_audio_cache.dart';

/// ফোনের ফাইলে অডিও জমা রাখে (প্রতি আয়াতে একটি mp3 ফাইল)।
class FileAyahAudioCache implements AyahAudioCache {
  FileAyahAudioCache(this.root);

  final Directory root;
  final Map<int, Future<bool>> _inflight = <int, Future<bool>>{};
  int? _known;

  /// এর চেয়ে ছোট ফাইলকে ভুল (যেমন ত্রুটির পাতা) ধরা হয়।
  static const int _minBytes = 1000;

  File _file(int number) =>
      File('${root.path}${Platform.pathSeparator}$number.mp3');

  @override
  Future<String?> localPath(int number) async {
    try {
      final File f = _file(number);
      if (await f.exists() && await f.length() > _minBytes) return f.path;
    } catch (_) {
      // পড়া না গেলে নেই ধরা হয়।
    }
    return null;
  }

  @override
  Future<bool> ensure(int number, String url) {
    final Future<bool>? running = _inflight[number];
    if (running != null) return running;
    final Future<bool> job = _download(number, url).whenComplete(() {
      _inflight.remove(number);
    });
    _inflight[number] = job;
    return job;
  }

  Future<bool> _download(int number, String url) async {
    if (await localPath(number) != null) return true;

    final HttpClient client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    File? part;
    try {
      await root.create(recursive: true);
      final HttpClientRequest req = await client.getUrl(Uri.parse(url));
      final HttpClientResponse res =
          await req.close().timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) {
        await res.drain<void>();
        return false;
      }

      part = File('${_file(number).path}.part');
      final IOSink sink = part.openWrite();
      try {
        await sink.addStream(res.timeout(const Duration(seconds: 30)));
      } finally {
        await sink.close();
      }

      final int len = await part.length();
      if (len <= _minBytes) {
        await part.delete();
        return false;
      }
      await part.rename(_file(number).path);
      final int? known = _known;
      if (known != null) _known = known + len;
      return true;
    } catch (_) {
      try {
        if (part != null && await part.exists()) await part.delete();
      } catch (_) {
        // মুছতে না পারলেও চলে।
      }
      return false;
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<int> sizeBytes() async {
    final int? known = _known;
    if (known != null) return known;
    int total = 0;
    try {
      if (await root.exists()) {
        await for (final FileSystemEntity e in root.list()) {
          if (e is File) total += await e.length();
        }
      }
    } catch (_) {
      // গোনা না গেলে যতটুকু গোনা হয়েছে ততটুকুই।
    }
    _known = total;
    return total;
  }

  @override
  Future<void> clear() async {
    try {
      if (await root.exists()) await root.delete(recursive: true);
    } catch (_) {
      // মুছতে না পারলে পরের বার আবার চেষ্টা।
    }
    _known = 0;
  }
}