import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/features/audio/domain/network_gate.dart';

/// "শুধু ওয়াইফাইতে নামান" সুইচের পছন্দ। না থাকলে চালু ধরা হয়।
class SharedPrefsWifiOnlyStore implements WifiOnlyStore {
  const SharedPrefsWifiOnlyStore();

  static const String _key = 'audio_wifi_only';

  @override
  Future<bool> load() async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      return p.getBool(_key) ?? true;
    } catch (_) {
      return true;
    }
  }

  @override
  Future<void> save(bool wifiOnly) async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      await p.setBool(_key, wifiOnly);
    } catch (_) {
      // সংরক্ষণ না হলে পরেরবার চালু অবস্থায় শুরু হবে।
    }
  }
}
