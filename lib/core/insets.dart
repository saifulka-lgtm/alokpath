import 'package:flutter/widgets.dart';

/// পর্দার চারপাশের ফাঁকা জায়গা। নিচে ফোনের সিস্টেম-বারের উচ্চতা যোগ হয়,
/// যাতে শেষ লেখা বারের নিচে ঢাকা না পড়ে।
EdgeInsets screenPadding(BuildContext context, {double base = 16}) {
  return EdgeInsets.fromLTRB(
    base,
    base,
    base,
    base + MediaQuery.paddingOf(context).bottom,
  );
}