import 'package:adhan_dart/adhan_dart.dart' as adhan;

import 'package:alokpath/features/prayer/domain/district.dart';
import 'package:alokpath/l10n/qibla_strings.dart';

/// কিবলার কোণ (ডিগ্রি), উত্তর থেকে ঘড়ির কাঁটার দিকে। ০ থেকে ৩৬০-এর কম।
double qiblaBearing(District district) {
  return adhan.Qibla.qibla(
    adhan.Coordinates(district.latitude, district.longitude),
  );
}

/// কোণকে ৮ দিকের একটির বাংলা নামে বদলায়। যেমন ২৭৭.৬ -> "পশ্চিম"।
String compassDirectionBn(double degrees) {
  final double d = ((degrees % 360) + 360) % 360;
  final int index = ((d + 22.5) ~/ 45) % 8;
  return QiblaStrings.directions[index];
}