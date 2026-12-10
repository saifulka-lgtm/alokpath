final RegExp _verseKeyPattern = RegExp(r'^\d{1,3}:\d{1,3}$');

/// আয়াতের কী "সূরা:আয়াত" রূপে আছে কি না। যেমন "2:255" সঠিক।
bool isValidVerseKey(String value) => _verseKeyPattern.hasMatch(value);

/// ভুল কী হলে ArgumentError ছোঁড়ে।
void checkVerseKey(String value) {
  if (!isValidVerseKey(value)) {
    throw ArgumentError.value(value, 'verseKey', 'আয়াতের কী "সূরা:আয়াত" রূপে হতে হবে');
  }
}