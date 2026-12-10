/// একটি এলাকা (জেলা) ও তার স্থানাঙ্ক।
///
/// স্থানাঙ্কের উৎস: nuhil/bangladesh-geocode ডেটাসেট (MIT লাইসেন্স), যেখানে জেলা
/// প্রশাসকের কার্যালয়ের আনুমানিক অবস্থান দেওয়া। সতর্কতা: এর সঠিকতা আলাদা সরকারি
/// উৎসে এখনও মেলানো হয়নি।
class District {
  const District({
    required this.id,
    required this.nameBn,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String nameBn;
  final double latitude;
  final double longitude;
}

/// তালিকার প্রথম কয়টি বিভাগীয় শহর (বাছাই-পাতায় আলাদা করে দেখানো হয়)।
const int kMainDistrictCount = 8;

/// ৬৪ জেলা। প্রথম ৮টি বিভাগীয় শহর (ঢাকা প্রথমে, কারণ এটি ডিফল্ট), বাকিগুলো বাংলা বর্ণক্রমে।
/// আইডি কখনও বদলাবেন না, কারণ ফোনে সংরক্ষিত বাছাই এই আইডি দিয়ে মেলে।
const List<District> kDistricts = <District>[
  District(id: 'dhaka', nameBn: 'ঢাকা', latitude: 23.7115, longitude: 90.4111),
  District(id: 'chattogram', nameBn: 'চট্টগ্রাম', latitude: 22.3351, longitude: 91.8341),
  District(id: 'rajshahi', nameBn: 'রাজশাহী', latitude: 24.3723, longitude: 88.5631),
  District(id: 'khulna', nameBn: 'খুলনা', latitude: 22.8158, longitude: 89.5687),
  District(id: 'barishal', nameBn: 'বরিশাল', latitude: 22.7004, longitude: 90.3732),
  District(id: 'sylhet', nameBn: 'সিলেট', latitude: 24.8898, longitude: 91.8698),
  District(id: 'rangpur', nameBn: 'রংপুর', latitude: 25.7558, longitude: 89.2445),
  District(id: 'mymensingh', nameBn: 'ময়মনসিংহ', latitude: 24.7466, longitude: 90.4072),
  District(id: 'coxsbazar', nameBn: 'কক্সবাজার', latitude: 21.4432, longitude: 91.9738),
  District(id: 'kishoreganj', nameBn: 'কিশোরগঞ্জ', latitude: 24.4449, longitude: 90.7766),
  District(id: 'comilla', nameBn: 'কুমিল্লা', latitude: 23.4683, longitude: 91.1788),
  District(id: 'kushtia', nameBn: 'কুষ্টিয়া', latitude: 23.9013, longitude: 89.1205),
  District(id: 'kurigram', nameBn: 'কুড়িগ্রাম', latitude: 25.8054, longitude: 89.6362),
  District(id: 'khagrachhari', nameBn: 'খাগড়াছড়ি', latitude: 23.1193, longitude: 91.9847),
  District(id: 'gaibandha', nameBn: 'গাইবান্ধা', latitude: 25.3288, longitude: 89.5281),
  District(id: 'gazipur', nameBn: 'গাজীপুর', latitude: 24.0023, longitude: 90.4264),
  District(id: 'gopalganj', nameBn: 'গোপালগঞ্জ', latitude: 23.0051, longitude: 89.8266),
  District(id: 'chandpur', nameBn: 'চাঁদপুর', latitude: 23.2333, longitude: 90.6713),
  District(id: 'chapainawabganj', nameBn: 'চাঁপাইনবাবগঞ্জ', latitude: 24.5965, longitude: 88.2775),
  District(id: 'chuadanga', nameBn: 'চুয়াডাঙ্গা', latitude: 23.6402, longitude: 88.8418),
  District(id: 'jamalpur', nameBn: 'জামালপুর', latitude: 24.9375, longitude: 89.9378),
  District(id: 'joypurhat', nameBn: 'জয়পুরহাট', latitude: 25.0964, longitude: 89.0400),
  District(id: 'jhalakathi', nameBn: 'ঝালকাঠি', latitude: 22.6423, longitude: 90.2004),
  District(id: 'jhenaidah', nameBn: 'ঝিনাইদহ', latitude: 23.5448, longitude: 89.1539),
  District(id: 'tangail', nameBn: 'টাঙ্গাইল', latitude: 24.2641, longitude: 89.9180),
  District(id: 'thakurgaon', nameBn: 'ঠাকুরগাঁও', latitude: 26.0337, longitude: 88.4617),
  District(id: 'dinajpur', nameBn: 'দিনাজপুর', latitude: 25.6217, longitude: 88.6355),
  District(id: 'naogaon', nameBn: 'নওগাঁ', latitude: 24.8326, longitude: 88.9249),
  District(id: 'narail', nameBn: 'নড়াইল', latitude: 23.1725, longitude: 89.5127),
  District(id: 'narsingdi', nameBn: 'নরসিংদী', latitude: 23.9322, longitude: 90.7154),
  District(id: 'natore', nameBn: 'নাটোর', latitude: 24.4206, longitude: 89.0003),
  District(id: 'narayanganj', nameBn: 'নারায়ণগঞ্জ', latitude: 23.6337, longitude: 90.4965),
  District(id: 'nilphamari', nameBn: 'নীলফামারী', latitude: 25.9318, longitude: 88.8560),
  District(id: 'netrokona', nameBn: 'নেত্রকোণা', latitude: 24.8710, longitude: 90.7279),
  District(id: 'noakhali', nameBn: 'নোয়াখালী', latitude: 22.8696, longitude: 91.0994),
  District(id: 'panchagarh', nameBn: 'পঞ্চগড়', latitude: 26.3411, longitude: 88.5542),
  District(id: 'patuakhali', nameBn: 'পটুয়াখালী', latitude: 22.3596, longitude: 90.3299),
  District(id: 'pabna', nameBn: 'পাবনা', latitude: 23.9985, longitude: 89.2336),
  District(id: 'pirojpur', nameBn: 'পিরোজপুর', latitude: 22.5781, longitude: 89.9984),
  District(id: 'faridpur', nameBn: 'ফরিদপুর', latitude: 23.6071, longitude: 89.8429),
  District(id: 'feni', nameBn: 'ফেনী', latitude: 23.0232, longitude: 91.3841),
  District(id: 'bogura', nameBn: 'বগুড়া', latitude: 24.8465, longitude: 89.3778),
  District(id: 'barguna', nameBn: 'বরগুনা', latitude: 22.1592, longitude: 90.1256),
  District(id: 'bagerhat', nameBn: 'বাগেরহাট', latitude: 22.6516, longitude: 89.7859),
  District(id: 'bandarban', nameBn: 'বান্দরবান', latitude: 22.1953, longitude: 92.2184),
  District(id: 'brahmanbaria', nameBn: 'ব্রাহ্মণবাড়িয়া', latitude: 23.9571, longitude: 91.1119),
  District(id: 'bhola', nameBn: 'ভোলা', latitude: 22.6859, longitude: 90.6482),
  District(id: 'magura', nameBn: 'মাগুরা', latitude: 23.4873, longitude: 89.4200),
  District(id: 'madaripur', nameBn: 'মাদারীপুর', latitude: 23.1641, longitude: 90.1897),
  District(id: 'manikganj', nameBn: 'মানিকগঞ্জ', latitude: 23.8602, longitude: 90.0018),
  District(id: 'munshiganj', nameBn: 'মুন্সিগঞ্জ', latitude: 23.5436, longitude: 90.5354),
  District(id: 'meherpur', nameBn: 'মেহেরপুর', latitude: 23.7622, longitude: 88.6318),
  District(id: 'moulvibazar', nameBn: 'মৌলভীবাজার', latitude: 24.4829, longitude: 91.7774),
  District(id: 'jashore', nameBn: 'যশোর', latitude: 23.1664, longitude: 89.2081),
  District(id: 'rangamati', nameBn: 'রাঙ্গামাটি', latitude: 22.6556, longitude: 92.1754),
  District(id: 'rajbari', nameBn: 'রাজবাড়ী', latitude: 23.7574, longitude: 89.6445),
  District(id: 'lakshmipur', nameBn: 'লক্ষ্মীপুর', latitude: 22.9425, longitude: 90.8412),
  District(id: 'lalmonirhat', nameBn: 'লালমনিরহাট', latitude: 25.9165, longitude: 89.4532),
  District(id: 'shariatpur', nameBn: 'শরীয়তপুর', latitude: 23.2060, longitude: 90.3478),
  District(id: 'sherpur', nameBn: 'শেরপুর', latitude: 25.0205, longitude: 90.0153),
  District(id: 'satkhira', nameBn: 'সাতক্ষীরা', latitude: 22.7181, longitude: 89.0687),
  District(id: 'sirajganj', nameBn: 'সিরাজগঞ্জ', latitude: 24.4534, longitude: 89.7007),
  District(id: 'sunamganj', nameBn: 'সুনামগঞ্জ', latitude: 25.0658, longitude: 91.3950),
  District(id: 'habiganj', nameBn: 'হবিগঞ্জ', latitude: 24.3749, longitude: 91.4155),
];

/// আইডি দিয়ে এলাকা খোঁজে। না পেলে ঢাকা দেয়।
District districtById(String? id) {
  return kDistricts.firstWhere(
    (District d) => d.id == id,
    orElse: () => kDistricts.first,
  );
}