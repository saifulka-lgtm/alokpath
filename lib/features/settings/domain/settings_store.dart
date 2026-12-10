/// সেটিংস ফোনে রাখার চুক্তি।
abstract class SettingsStore {
  Future<String?> readDistrictId();
  Future<void> writeDistrictId(String id);
  Future<double?> readTextScale();
  Future<void> writeTextScale(double value);

  /// রিমাইন্ডার চালু থাকা ওয়াক্তগুলোর নাম (যেমন "fajr")। কিছু না থাকলে null।
  Future<Set<String>?> readReminders();
  Future<void> writeReminders(Set<String> kinds);

  /// হিজরি তারিখ সমন্বয় (-১, ০, ১)। সংরক্ষিত না থাকলে null।
  Future<int?> readHijriAdjust();
  Future<void> writeHijriAdjust(int value);

  /// হাতে বেছে নেওয়া প্রথম রোজা ("yyyy-MM-dd")। null দিলে মুছে যায়।
  Future<String?> readRamadanStart();
  Future<void> writeRamadanStart(String? isoDate);

  /// সেহরির শেষ সময় ফজরের কত মিনিট আগে।
  Future<int?> readSehriMargin();
  Future<void> writeSehriMargin(int minutes);

  Future<bool?> readSehriReminder();
  Future<void> writeSehriReminder(bool on);

  Future<bool?> readIftarReminder();
  Future<void> writeIftarReminder(bool on);
}

/// মেমরিতে রাখা সংস্করণ। টেস্টে এবং ডিফল্ট হিসেবে ব্যবহার হয়; ফোন বন্ধ করলে হারায়।
class MemorySettingsStore implements SettingsStore {
  MemorySettingsStore({
    this.districtId,
    this.textScale,
    this.reminders,
    this.hijriAdjust,
    this.ramadanStart,
    this.sehriMargin,
    this.sehriReminder,
    this.iftarReminder,
  });

  String? districtId;
  double? textScale;
  Set<String>? reminders;
  int? hijriAdjust;
  String? ramadanStart;
  int? sehriMargin;
  bool? sehriReminder;
  bool? iftarReminder;

  @override
  Future<String?> readDistrictId() async => districtId;

  @override
  Future<void> writeDistrictId(String id) async => districtId = id;

  @override
  Future<double?> readTextScale() async => textScale;

  @override
  Future<void> writeTextScale(double value) async => textScale = value;

  @override
  Future<Set<String>?> readReminders() async => reminders;

  @override
  Future<void> writeReminders(Set<String> kinds) async => reminders = Set<String>.of(kinds);

  @override
  Future<int?> readHijriAdjust() async => hijriAdjust;

  @override
  Future<void> writeHijriAdjust(int value) async => hijriAdjust = value;

  @override
  Future<String?> readRamadanStart() async => ramadanStart;

  @override
  Future<void> writeRamadanStart(String? isoDate) async => ramadanStart = isoDate;

  @override
  Future<int?> readSehriMargin() async => sehriMargin;

  @override
  Future<void> writeSehriMargin(int minutes) async => sehriMargin = minutes;

  @override
  Future<bool?> readSehriReminder() async => sehriReminder;

  @override
  Future<void> writeSehriReminder(bool on) async => sehriReminder = on;

  @override
  Future<bool?> readIftarReminder() async => iftarReminder;

  @override
  Future<void> writeIftarReminder(bool on) async => iftarReminder = on;
}