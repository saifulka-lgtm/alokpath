import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/features/onboarding/domain/onboarding_store.dart';

/// স্বাগত-পাতা দেখা হয়েছে কি না ফোনে রাখে।
/// সংরক্ষণ কাজ না করলে স্বাগত-পাতা দেখানো হয় না, যাতে ব্যবহারকারী আটকে না যায়।
class SharedPrefsOnboardingStore implements OnboardingStore {
  static const String _key = 'onboarding_seen';

  @override
  Future<bool> seen() async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      return p.getBool(_key) ?? false;
    } catch (_) {
      return true;
    }
  }

  @override
  Future<void> markSeen() async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      await p.setBool(_key, true);
    } catch (_) {}
  }
}