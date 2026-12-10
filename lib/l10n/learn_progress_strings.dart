/// কুইজের অগ্রগতির বাংলা লেখা।
class LearnProgressStrings {
  const LearnProgressStrings._();

  static String best(String score, String total, String attempts) =>
      'সর্বোচ্চ স্কোর: $score / $total · মোট চেষ্টা: $attempts বার';
}