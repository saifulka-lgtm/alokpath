/// স্বাগত-পাতা দেখা হয়েছে কি না, তার চুক্তি।
abstract class OnboardingStore {
  Future<bool> seen();
  Future<void> markSeen();
}

/// মেমরিতে রাখা সংস্করণ। ডিফল্টে "দেখা হয়ে গেছে", যাতে টেস্টে স্বাগত-পাতা না আসে।
class MemoryOnboardingStore implements OnboardingStore {
  // ঘরটি ব্যক্তিগত (_seen), কিন্তু বাইরে থেকে নাম দেওয়া হয় seen:, তাই এই মন্তব্য।
  // ignore: prefer_initializing_formals
  MemoryOnboardingStore({bool seen = true}) : _seen = seen;

  bool _seen;

  @override
  Future<bool> seen() async => _seen;

  @override
  Future<void> markSeen() async {
    _seen = true;
  }
}