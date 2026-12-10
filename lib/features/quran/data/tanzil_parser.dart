final RegExp _tanzilLine = RegExp(r'^(\d{1,3})\|(\d{1,3})\|(.*)$');

/// Tanzil-এর `সূরা|আয়াত|লেখা` ফর্ম্যাট পড়ে `"সূরা:আয়াত"` -> লেখা মানচিত্র বানায়।
/// `#` দিয়ে শুরু হওয়া মন্তব্য, ফাঁকা লাইন ও ফর্ম্যাট-না-মেলা লাইন বাদ যায়।
/// লেখা একটুও বদলানো হয় না।
Map<String, String> parseTanzil(String raw) {
  final Map<String, String> out = <String, String>{};
  final String clean = raw.replaceAll('\uFEFF', '');
  for (final String line in clean.split(RegExp(r'\r?\n'))) {
    final String t = line.trim();
    if (t.isEmpty || t.startsWith('#')) continue;
    final RegExpMatch? m = _tanzilLine.firstMatch(t);
    if (m == null) continue;
    final int chapter = int.parse(m.group(1)!);
    final int verse = int.parse(m.group(2)!);
    out['$chapter:$verse'] = m.group(3)!;
  }
  return out;
}