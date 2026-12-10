/// কম্পাসের কাঁপুনি কমাতে নতুন পাঠকে আগের পাঠের সাথে মিলিয়ে নরম করে।
/// [previous] না থাকলে (প্রথম পাঠ) নতুন মানই ফেরত দেয়। ০/৩৬০-এর সীমা পার হওয়ার
/// সময়ও ছোট পথে ঘোরে (যেমন ৩৫০° থেকে ১০°-এ গেলে ২০° পথ)। ফল ০ থেকে ৩৬০-এর কম।
/// [alpha] ০ হলে আগের মান, ১ হলে নতুন মান।
double smoothHeading(double? previous, double next, {double alpha = 0.25}) {
  if (previous == null) return next;
  final double delta = ((next - previous + 540) % 360) - 180;
  return (previous + alpha * delta + 360) % 360;
}
