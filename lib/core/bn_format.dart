/// ইংরেজি সংখ্যাকে বাংলা সংখ্যায় বদলায়। যেমন "12:05" -> "১২:০৫"।
String toBnDigits(String input) {
  const String en = '0123456789';
  const String bn = '০১২৩৪৫৬৭৮৯';
  final StringBuffer buffer = StringBuffer();
  for (final String ch in input.split('')) {
    final int i = en.indexOf(ch);
    buffer.write(i == -1 ? ch : bn[i]);
  }
  return buffer.toString();
}

String _two(int n) => n.toString().padLeft(2, '0');

/// সময়কে ১২ ঘণ্টার বাংলা রূপে দেখায়। যেমন "০৪:৪৮ এএম"।
String formatClock12(DateTime t) {
  final int hour12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final String suffix = t.hour < 12 ? 'এএম' : 'পিএম';
  return '${toBnDigits('${_two(hour12)}:${_two(t.minute)}')} $suffix';
}

/// বাকি সময়কে "০২:১৫:০৩" রূপে দেখায়।
String formatCountdown(Duration d) {
  final int total = d.isNegative ? 0 : d.inSeconds;
  final int h = total ~/ 3600;
  final int m = (total % 3600) ~/ 60;
  final int s = total % 60;
  return toBnDigits('${_two(h)}:${_two(m)}:${_two(s)}');
}