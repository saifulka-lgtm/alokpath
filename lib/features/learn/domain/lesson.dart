import 'package:alokpath/features/learn/domain/arabic_letters.dart';
import 'package:alokpath/features/learn/domain/harakat.dart';

enum LessonKind { letters, harakat }

/// একটি পাঠ: কয়েকটি হরফ বা হরকত একসাথে শেখা।
class Lesson {
  const Lesson({
    required this.id,
    required this.titleBn,
    required this.kind,
    required this.itemIds,
  });

  final String id;
  final String titleBn;
  final LessonKind kind;

  /// হরফের (ArabicLetter.id) বা হরকতের (Harakah.id) আইডি।
  final List<String> itemIds;
}

/// অনুশীলনে এত শতাংশ বা বেশি ঠিক হলে পাঠ সম্পন্ন ধরা হয়।
const int kPassPercent = 80;

bool isPassing(int score, int total) =>
    total > 0 && score * 100 >= total * kPassPercent;

/// পাঠের ক্রম নূরানী পদ্ধতির ধাপ-ক্রম অনুসরণে সাজানো। ভাগ ও ক্রম যাচাই বাকি।
/// হরফের ভাগ বইয়ের ছবি থেকে পড়া (২৮ হরফ বই থেকে; হামযা ইমাম সাহেবের মতামতে শেষ পাঠে যোগ)। হরকতের
/// জবর-জের-পেশ-জযম বইয়ের ক্রমে; বাকিগুলোর ক্রম আমাদের সাজানো।
const List<Lesson> kLessons = <Lesson>[
  Lesson(
    id: 'letters-1',
    titleBn: 'হরফ-পাঠ ১',
    kind: LessonKind.letters,
    itemIds: <String>['alif', 'mim', 'tah', 'zah'],
  ),
  Lesson(
    id: 'letters-2',
    titleBn: 'হরফ-পাঠ ২',
    kind: LessonKind.letters,
    itemIds: <String>['ba', 'ta', 'tha', 'fa', 'kaf'],
  ),
  Lesson(
    id: 'letters-3',
    titleBn: 'হরফ-পাঠ ৩',
    kind: LessonKind.letters,
    itemIds: <String>['jim', 'ha_big', 'kha'],
  ),
  Lesson(
    id: 'letters-4',
    titleBn: 'হরফ-পাঠ ৪',
    kind: LessonKind.letters,
    itemIds: <String>['ra', 'zay', 'waw', 'dal', 'dhal'],
  ),
  Lesson(
    id: 'letters-5',
    titleBn: 'হরফ-পাঠ ৫',
    kind: LessonKind.letters,
    itemIds: <String>['sin', 'shin', 'sad', 'dad'],
  ),
  Lesson(
    id: 'letters-6',
    titleBn: 'হরফ-পাঠ ৬',
    kind: LessonKind.letters,
    itemIds: <String>['nun', 'qaf', 'lam'],
  ),
  Lesson(
    id: 'letters-7',
    titleBn: 'হরফ-পাঠ ৭',
    kind: LessonKind.letters,
    itemIds: <String>['ghain', 'ain'],
  ),
  Lesson(
    id: 'letters-8',
    titleBn: 'হরফ-পাঠ ৮',
    kind: LessonKind.letters,
    itemIds: <String>['ya', 'ha_small', 'hamza'],
  ),
  Lesson(
    id: 'harakat-1',
    titleBn: 'হরকত-পাঠ ১',
    kind: LessonKind.harakat,
    itemIds: <String>['fatha', 'kasra', 'damma'],
  ),
  Lesson(
    id: 'harakat-2',
    titleBn: 'হরকত-পাঠ ২',
    kind: LessonKind.harakat,
    itemIds: <String>['sukun', 'shadda'],
  ),
  Lesson(
    id: 'harakat-3',
    titleBn: 'হরকত-পাঠ ৩',
    kind: LessonKind.harakat,
    itemIds: <String>['fathatan', 'kasratan', 'dammatan'],
  ),
  Lesson(
    id: 'harakat-4',
    titleBn: 'হরকত-পাঠ ৪',
    kind: LessonKind.harakat,
    itemIds: <String>['dagger_alef'],
  ),
];

/// পাঠের হরফগুলো (শুধু letters পাঠে)।
List<ArabicLetter> lessonLetters(Lesson lesson) {
  if (lesson.kind != LessonKind.letters) return <ArabicLetter>[];
  return <ArabicLetter>[
    for (final String id in lesson.itemIds)
      kArabicLetters.firstWhere((ArabicLetter l) => l.id == id),
  ];
}

/// পাঠের হরকতগুলো (শুধু harakat পাঠে)।
List<Harakah> lessonMarks(Lesson lesson) {
  if (lesson.kind != LessonKind.harakat) return <Harakah>[];
  return <Harakah>[
    for (final String id in lesson.itemIds)
      kHarakat.firstWhere((Harakah h) => h.id == id),
  ];
}

/// পাঠের নামগুলো এক লাইনে, যেমন "আলিফ · মীম · তোয়া · যোয়া"।
String lessonSummaryBn(Lesson lesson) {
  final List<String> names = lesson.kind == LessonKind.letters
      ? lessonLetters(lesson).map((ArabicLetter l) => l.nameBn).toList()
      : lessonMarks(lesson).map((Harakah h) => h.nameBn).toList();
  return names.join(' · ');
}