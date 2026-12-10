import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter/foundation.dart';

/// থিমের পছন্দ রাখার চুক্তি ("system", "light" বা "dark")।
abstract class ThemeModeStore {
  Future<String?> read();
  Future<void> write(String value);
}

/// মেমরিতে রাখা সংস্করণ (টেস্ট ও ডিফল্টের জন্য)।
class MemoryThemeModeStore implements ThemeModeStore {
  String? _value;

  @override
  Future<String?> read() async => _value;

  @override
  Future<void> write(String value) async {
    _value = value;
  }
}

/// থিমের বর্তমান পছন্দ ধরে রাখে। বদলালে যারা শুনছে তাদের জানায়।
class ThemeModeController extends ChangeNotifier {
  ThemeModeController(this._store);

  final ThemeModeStore _store;
  ThemeMode _mode = ThemeMode.system;

  ThemeMode get mode => _mode;

  /// অচেনা বা ফাঁকা মানে "ফোনের মতো"।
  static ThemeMode parse(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  /// ফোন থেকে পছন্দ পড়ে। না পারলে "ফোনের মতো"।
  Future<void> load() async {
    try {
      _mode = parse(await _store.read());
    } catch (_) {
      _mode = ThemeMode.system;
    }
    notifyListeners();
  }

  Future<void> setMode(ThemeMode mode) async {
    _mode = mode;
    notifyListeners();
    try {
      await _store.write(mode.name);
    } catch (_) {
      // সংরক্ষণ না হলেও এই চালানোয় থিম বদলে থাকবে।
    }
  }
}