import 'package:adhan_dart/adhan_dart.dart';

class City {
  final String name, bn; // division headquarter
  final double lat, lng;
  const City(this.name, this.bn, this.lat, this.lng);
}

const cities = [
  City('Dhaka', 'ঢাকা', 23.8103, 90.4125),
  City('Chattogram', 'চট্টগ্রাম', 22.3569, 91.7832),
  City('Rajshahi', 'রাজশাহী', 24.3745, 88.6042),
  City('Khulna', 'খুলনা', 22.8456, 89.5403),
  City('Barishal', 'বরিশাল', 22.7010, 90.3535),
  City('Sylhet', 'সিলেট', 24.8949, 91.8687),
  City('Rangpur', 'রংপুর', 25.7439, 89.2752),
  City('Mymensingh', 'ময়মনসিংহ', 24.7471, 90.4203),
];
const prayerBn = ['ফজর', 'যোহর', 'আসর', 'মাগরিব', 'এশা'];

const prayerNames = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

/// Returns the 5 prayer times (local time) for the given day.
List<DateTime> timesFor(City c, DateTime day) {
  final params = CalculationMethod.karachi.getParameters();
  params.madhab = Madhab.hanafi; // Bangladesh: Hanafi Asr
  final pt = PrayerTimes(
    coordinates: Coordinates(c.lat, c.lng),
    date: DateTime(day.year, day.month, day.day),
    calculationParameters: params,
  );
  return [pt.fajr, pt.dhuhr, pt.asr, pt.maghrib, pt.isha]
      .map((t) => t.toLocal())
      .toList();
}
