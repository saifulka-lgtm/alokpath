/// খতম পাতার "পড়ুন" বোতামের লেখা।
class KhatamReadStrings {
  const KhatamReadStrings._();

  static String readNext(String juz) => 'পারা $juz পড়ুন';
  static const String hint =
      'পারার শুরুর আয়াত খুলবে। পড়া শেষ হলে নিজে "+" চেপে গুনে রাখুন।';
  static const String unavailable =
      'এই পারার সূরা এখন অ্যাপে নেই। কুরআনের পূর্ণ ফাইল না থাকলে এমন হয়।';
}