import 'package:adhan/adhan.dart';

/// A place the user can compute prayer times for.
///
/// The app deliberately ships a city list instead of requesting GPS: prayer
/// times only need coordinates accurate to a few kilometres, and avoiding a
/// location permission keeps the store listing and the privacy story simple.
class City {
  const City({
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.method,
  });

  final String name;
  final String country;
  final double latitude;
  final double longitude;
  final CalculationMethod method;

  Coordinates get coordinates => Coordinates(latitude, longitude);

  String get id => '$name|$country';

  String get label => '$name، $country';

  static const City makkah = City(
    name: 'مكة المكرمة',
    country: 'السعودية',
    latitude: 21.3891,
    longitude: 39.8579,
    method: CalculationMethod.umm_al_qura,
  );

  /// Ordered roughly by how often they are picked.
  static const List<City> all = [
    makkah,
    City(
      name: 'المدينة المنورة',
      country: 'السعودية',
      latitude: 24.4686,
      longitude: 39.6142,
      method: CalculationMethod.umm_al_qura,
    ),
    City(
      name: 'الرياض',
      country: 'السعودية',
      latitude: 24.7136,
      longitude: 46.6753,
      method: CalculationMethod.umm_al_qura,
    ),
    City(
      name: 'جدة',
      country: 'السعودية',
      latitude: 21.4858,
      longitude: 39.1925,
      method: CalculationMethod.umm_al_qura,
    ),
    City(
      name: 'الدمام',
      country: 'السعودية',
      latitude: 26.3927,
      longitude: 49.9777,
      method: CalculationMethod.umm_al_qura,
    ),
    City(
      name: 'صنعاء',
      country: 'اليمن',
      latitude: 15.3694,
      longitude: 44.1910,
      method: CalculationMethod.umm_al_qura,
    ),
    City(
      name: 'عدن',
      country: 'اليمن',
      latitude: 12.7855,
      longitude: 45.0187,
      method: CalculationMethod.umm_al_qura,
    ),
    City(
      name: 'تعز',
      country: 'اليمن',
      latitude: 13.5795,
      longitude: 44.0209,
      method: CalculationMethod.umm_al_qura,
    ),
    City(
      name: 'الحديدة',
      country: 'اليمن',
      latitude: 14.7978,
      longitude: 42.9545,
      method: CalculationMethod.umm_al_qura,
    ),
    City(
      name: 'المكلا',
      country: 'اليمن',
      latitude: 14.5426,
      longitude: 49.1242,
      method: CalculationMethod.umm_al_qura,
    ),
    City(
      name: 'إب',
      country: 'اليمن',
      latitude: 13.9667,
      longitude: 44.1833,
      method: CalculationMethod.umm_al_qura,
    ),
    City(
      name: 'دبي',
      country: 'الإمارات',
      latitude: 25.2048,
      longitude: 55.2708,
      method: CalculationMethod.dubai,
    ),
    City(
      name: 'أبوظبي',
      country: 'الإمارات',
      latitude: 24.4539,
      longitude: 54.3773,
      method: CalculationMethod.dubai,
    ),
    City(
      name: 'الدوحة',
      country: 'قطر',
      latitude: 25.2854,
      longitude: 51.5310,
      method: CalculationMethod.qatar,
    ),
    City(
      name: 'الكويت',
      country: 'الكويت',
      latitude: 29.3759,
      longitude: 47.9774,
      method: CalculationMethod.kuwait,
    ),
    City(
      name: 'المنامة',
      country: 'البحرين',
      latitude: 26.2285,
      longitude: 50.5860,
      method: CalculationMethod.umm_al_qura,
    ),
    City(
      name: 'مسقط',
      country: 'عُمان',
      latitude: 23.5880,
      longitude: 58.3829,
      method: CalculationMethod.umm_al_qura,
    ),
    City(
      name: 'القاهرة',
      country: 'مصر',
      latitude: 30.0444,
      longitude: 31.2357,
      method: CalculationMethod.egyptian,
    ),
    City(
      name: 'الإسكندرية',
      country: 'مصر',
      latitude: 31.2001,
      longitude: 29.9187,
      method: CalculationMethod.egyptian,
    ),
    City(
      name: 'الخرطوم',
      country: 'السودان',
      latitude: 15.5007,
      longitude: 32.5599,
      method: CalculationMethod.egyptian,
    ),
    City(
      name: 'عمّان',
      country: 'الأردن',
      latitude: 31.9454,
      longitude: 35.9284,
      method: CalculationMethod.muslim_world_league,
    ),
    City(
      name: 'القدس',
      country: 'فلسطين',
      latitude: 31.7683,
      longitude: 35.2137,
      method: CalculationMethod.muslim_world_league,
    ),
    City(
      name: 'غزة',
      country: 'فلسطين',
      latitude: 31.5017,
      longitude: 34.4668,
      method: CalculationMethod.muslim_world_league,
    ),
    City(
      name: 'دمشق',
      country: 'سوريا',
      latitude: 33.5138,
      longitude: 36.2765,
      method: CalculationMethod.muslim_world_league,
    ),
    City(
      name: 'بيروت',
      country: 'لبنان',
      latitude: 33.8938,
      longitude: 35.5018,
      method: CalculationMethod.muslim_world_league,
    ),
    City(
      name: 'بغداد',
      country: 'العراق',
      latitude: 33.3152,
      longitude: 44.3661,
      method: CalculationMethod.muslim_world_league,
    ),
    City(
      name: 'الجزائر',
      country: 'الجزائر',
      latitude: 36.7538,
      longitude: 3.0588,
      method: CalculationMethod.muslim_world_league,
    ),
    City(
      name: 'تونس',
      country: 'تونس',
      latitude: 36.8065,
      longitude: 10.1815,
      method: CalculationMethod.muslim_world_league,
    ),
    City(
      name: 'الرباط',
      country: 'المغرب',
      latitude: 34.0209,
      longitude: -6.8416,
      method: CalculationMethod.muslim_world_league,
    ),
    City(
      name: 'الدار البيضاء',
      country: 'المغرب',
      latitude: 33.5731,
      longitude: -7.5898,
      method: CalculationMethod.muslim_world_league,
    ),
    City(
      name: 'طرابلس',
      country: 'ليبيا',
      latitude: 32.8872,
      longitude: 13.1913,
      method: CalculationMethod.muslim_world_league,
    ),
    City(
      name: 'نواكشوط',
      country: 'موريتانيا',
      latitude: 18.0735,
      longitude: -15.9582,
      method: CalculationMethod.muslim_world_league,
    ),
    City(
      name: 'مقديشو',
      country: 'الصومال',
      latitude: 2.0469,
      longitude: 45.3182,
      method: CalculationMethod.muslim_world_league,
    ),
    City(
      name: 'إسطنبول',
      country: 'تركيا',
      latitude: 41.0082,
      longitude: 28.9784,
      method: CalculationMethod.turkey,
    ),
    City(
      name: 'كراتشي',
      country: 'باكستان',
      latitude: 24.8607,
      longitude: 67.0011,
      method: CalculationMethod.karachi,
    ),
    City(
      name: 'جاكرتا',
      country: 'إندونيسيا',
      latitude: -6.2088,
      longitude: 106.8456,
      method: CalculationMethod.singapore,
    ),
    City(
      name: 'كوالالمبور',
      country: 'ماليزيا',
      latitude: 3.1390,
      longitude: 101.6869,
      method: CalculationMethod.singapore,
    ),
    City(
      name: 'لندن',
      country: 'بريطانيا',
      latitude: 51.5074,
      longitude: -0.1278,
      method: CalculationMethod.muslim_world_league,
    ),
    City(
      name: 'باريس',
      country: 'فرنسا',
      latitude: 48.8566,
      longitude: 2.3522,
      method: CalculationMethod.muslim_world_league,
    ),
    City(
      name: 'برلين',
      country: 'ألمانيا',
      latitude: 52.5200,
      longitude: 13.4050,
      method: CalculationMethod.muslim_world_league,
    ),
    City(
      name: 'نيويورك',
      country: 'أمريكا',
      latitude: 40.7128,
      longitude: -74.0060,
      method: CalculationMethod.north_america,
    ),
    City(
      name: 'تورونتو',
      country: 'كندا',
      latitude: 43.6532,
      longitude: -79.3832,
      method: CalculationMethod.north_america,
    ),
  ];

  static City byId(String? id) =>
      all.firstWhere((city) => city.id == id, orElse: () => makkah);
}
