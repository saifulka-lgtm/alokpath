import 'dart:math';

import 'package:alokpath/features/learn/domain/arabic_letters.dart';
import 'package:alokpath/features/learn/domain/harakat.dart';
import 'package:alokpath/features/learn/domain/lesson.dart';
import 'package:alokpath/features/learn/domain/quiz.dart';
import 'package:alokpath/l10n/learn_strings.dart';

QuizQuestion _question({
  required String prompt,
  required String glyph,
  required String correct,
  required List<String> pool,
  required Random rnd,
}) {
  final List<String> others = pool.where((String n) => n != correct).toList()
    ..shuffle(rnd);
  final List<String> options = <String>[correct, ...others.take(3)]..shuffle(rnd);
  return QuizQuestion(
    prompt: prompt,
    glyph: glyph,
    options: options,
    correctIndex: options.indexOf(correct),
  );
}

/// পাঠের প্রতিটি হরফ/হরকতের জন্য একটি প্রশ্ন বানায়। বিকল্পের ভুল উত্তর আসে
/// সব হরফ/হরকতের নাম থেকে।
List<QuizQuestion> buildLessonQuiz(Lesson lesson, {Random? random}) {
  final Random rnd = random ?? Random();
  final List<QuizQuestion> out = <QuizQuestion>[];

  if (lesson.kind == LessonKind.letters) {
    final List<String> pool =
        kArabicLetters.map((ArabicLetter l) => l.nameBn).toList();
    for (final ArabicLetter l in lessonLetters(lesson)) {
      out.add(_question(
        prompt: LearnStrings.quizLetterPrompt,
        glyph: l.char,
        correct: l.nameBn,
        pool: pool,
        rnd: rnd,
      ));
    }
  } else {
    final List<String> pool = kHarakat.map((Harakah h) => h.nameBn).toList();
    for (final Harakah h in lessonMarks(lesson)) {
      out.add(_question(
        prompt: LearnStrings.quizMarkPrompt,
        glyph: h.sample,
        correct: h.nameBn,
        pool: pool,
        rnd: rnd,
      ));
    }
  }

  out.shuffle(rnd);
  return out;
}