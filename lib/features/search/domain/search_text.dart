// খোঁজার জন্য লেখাকে এক রূপে আনার ছোট ছোট ফাংশন।

/// বাংলা ও আরবি অঙ্ককে ইংরেজি অঙ্কে বদলায়। যেমন "২:২৫৫" -> "2:255"।
String toAsciiDigits(String input) {
  const String bn = '০১২৩৪৫৬৭৮৯';
  const String ar = '٠١٢٣٤٥٦٧٨٩';
  final StringBuffer buffer = StringBuffer();
  for (final String ch in input.split('')) {
    int i = bn.indexOf(ch);
    if (i == -1) i = ar.indexOf(ch);
    buffer.write(i == -1 ? ch : '$i');
  }
  return buffer.toString();
}

/// আরবি লেখা থেকে হরকত, টান (ـ) ও কুরআনের ছোট চিহ্ন বাদ দেয় এবং
/// আলিফ, ইয়া, তা-মারবুতার রূপভেদ এক করে। খোঁজার জন্য।
String normalizeArabic(String input) {
  final StringBuffer buffer = StringBuffer();
  for (final int c in input.runes) {
    final bool mark = (c >= 0x064B && c <= 0x065F) ||
        c == 0x0670 ||
        c == 0x0640 ||
        (c >= 0x06D6 && c <= 0x06ED);
    if (mark) continue;

    if (c == 0x0622 || c == 0x0623 || c == 0x0625 || c == 0x0671) {
      buffer.writeCharCode(0x0627); // আলিফের রূপভেদ -> ا
    } else if (c == 0x0649) {
      buffer.writeCharCode(0x064A); // ى -> ي
    } else if (c == 0x0629) {
      buffer.writeCharCode(0x0647); // ة -> ه
    } else {
      buffer.writeCharCode(c);
    }
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// বাংলা লেখাকে এক রূপে আনে: অদৃশ্য জোড়া-চিহ্ন (ZWJ/ZWNJ) বাদ, ড়/ঢ়/য়-এর
/// সংযুক্ত ও ভাঙা রূপ এক, বাড়তি ফাঁকা বাদ, ইংরেজি অক্ষর ছোট হাতের।
String normalizeBengali(String input) {
  final StringBuffer buffer = StringBuffer();
  for (final int c in input.runes) {
    if (c == 0x200C || c == 0x200D) continue;
    if (c == 0x09DC) {
      buffer
        ..writeCharCode(0x09A1)
        ..writeCharCode(0x09BC);
    } else if (c == 0x09DD) {
      buffer
        ..writeCharCode(0x09A2)
        ..writeCharCode(0x09BC);
    } else if (c == 0x09DF) {
      buffer
        ..writeCharCode(0x09AF)
        ..writeCharCode(0x09BC);
    } else {
      buffer.writeCharCode(c);
    }
  }
  return buffer.toString().toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// লেখায় আরবি অক্ষর আছে কি না।
bool isArabicText(String input) => RegExp(r'[\u0600-\u06FF]').hasMatch(input);

/// স্বাভাবিক করা লেখাকে শব্দে ভাগ করে। ফাঁকা লেখায় খালি তালিকা।
List<String> tokensOf(String normalized) {
  if (normalized.isEmpty) return <String>[];
  return normalized.split(' ');
}

/// সব শব্দই লেখায় আছে কি না (যেকোনো ক্রমে)।
bool containsAllTokens(String text, List<String> tokens) {
  if (tokens.isEmpty) return false;
  for (final String t in tokens) {
    if (!text.contains(t)) return false;
  }
  return true;
}

/// সূরার নাম মেলানোর চাবি: ফাঁকা ও হাইফেন বাদ। "আল-ফাতিহা" ও "আল ফাতিহা" এক।
String nameKey(String input) {
  return normalizeBengali(input).replaceAll(RegExp(r'[\s\-\u2010-\u2015]'), '');
}

/// কাছাকাছি মেলানোর জন্য বাংলা লেখাকে আরও এক রূপে আনে (আগে [normalizeBengali] চালানো)।
/// ই/ঈ, উ/ঊ, ন/ণ, শ/ষ/স, জ/য, ত/ৎ এক; হসন্ত, নুক্তা, চন্দ্রবিন্দু ও বিসর্গ বাদ।
/// দুই দিকের লেখাতেই একই ফাংশন চলে, তাই তুলনা ঠিক থাকে।
String foldBengali(String normalized) {
  const Map<String, String> map = <String, String>{
    '\u09C0': '\u09BF', // ী -> ি
    '\u09C2': '\u09C1', // ূ -> ু
    '\u0988': '\u0987', // ঈ -> ই
    '\u098A': '\u0989', // ঊ -> উ
    '\u09A3': '\u09A8', // ণ -> ন
    '\u09B7': '\u09B8', // ষ -> স
    '\u09B6': '\u09B8', // শ -> স
    '\u09AF': '\u099C', // য -> জ
    '\u09CE': '\u09A4', // ৎ -> ত
    '\u098B': '\u09B0', // ঋ -> র
    '\u099E': '\u09A8', // ঞ -> ন
  };
  const Set<int> drop = <int>{0x09CD, 0x09BC, 0x0981, 0x0983};
  final StringBuffer buffer = StringBuffer();
  for (final int c in normalized.runes) {
    if (drop.contains(c)) continue;
    final String ch = String.fromCharCode(c);
    buffer.write(map[ch] ?? ch);
  }
  return buffer.toString();
}

/// কাছাকাছি মেলানোর জন্য আরবি লেখাকে আরও এক রূপে আনে (আগে [normalizeArabic] চালানো)।
/// হামযার রূপভেদ (ؤ ئ ء) ও ফার্সি কাফ এক করে।
String foldArabic(String normalized) {
  final StringBuffer buffer = StringBuffer();
  for (final int c in normalized.runes) {
    if (c == 0x0621) continue; // ء
    if (c == 0x0624) {
      buffer.writeCharCode(0x0648); // ؤ -> و
    } else if (c == 0x0626) {
      buffer.writeCharCode(0x064A); // ئ -> ي
    } else if (c == 0x06A9) {
      buffer.writeCharCode(0x0643); // ک -> ك
    } else {
      buffer.writeCharCode(c);
    }
  }
  return buffer.toString();
}

/// দুই শব্দের মধ্যে সর্বোচ্চ [maxDistance] টি অক্ষর যোগ/বাদ/বদলে মেলে কি না।
bool withinEditDistance(String a, String b, int maxDistance) {
  final List<int> x = a.runes.toList();
  final List<int> y = b.runes.toList();
  if ((x.length - y.length).abs() > maxDistance) return false;
  if (x.isEmpty || y.isEmpty) return x.length + y.length <= maxDistance;

  List<int> prev = List<int>.generate(y.length + 1, (int i) => i);
  for (int i = 1; i <= x.length; i++) {
    final List<int> cur = List<int>.filled(y.length + 1, 0);
    cur[0] = i;
    int rowMin = cur[0];
    for (int j = 1; j <= y.length; j++) {
      final int cost = x[i - 1] == y[j - 1] ? 0 : 1;
      int v = prev[j - 1] + cost;
      if (prev[j] + 1 < v) v = prev[j] + 1;
      if (cur[j - 1] + 1 < v) v = cur[j - 1] + 1;
      cur[j] = v;
      if (v < rowMin) rowMin = v;
    }
    if (rowMin > maxDistance) return false;
    prev = cur;
  }
  return prev[y.length] <= maxDistance;
}

/// শব্দের দৈর্ঘ্য অনুযায়ী কত ভুল সহ্য করা হবে (ছোট শব্দে কম, যাতে ভুল ফল না আসে)।
int allowedEdits(String token) {
  final int n = token.runes.length;
  if (n < 3) return 0;
  return n >= 7 ? 2 : 1;
}
