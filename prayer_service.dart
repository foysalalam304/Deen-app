import 'dart:math' as math;

/// Division headquarter used for prayer-time calculation.
class City {
  final String name, bn;
  final double lat, lng;
  const City(this.name, this.bn, this.lat, this.lng);
}

const cities = [
  City('Dhaka', 'à¦¢à¦¾à¦•à¦¾', 23.8103, 90.4125),
  City('Chattogram', 'à¦šà¦Ÿà§à¦Ÿà¦—à§à¦°à¦¾à¦®', 22.3569, 91.7832),
  City('Rajshahi', 'à¦°à¦¾à¦œà¦¶à¦¾à¦¹à§€', 24.3745, 88.6042),
  City('Khulna', 'à¦–à§à¦²à¦¨à¦¾', 22.8456, 89.5403),
  City('Barishal', 'à¦¬à¦°à¦¿à¦¶à¦¾à¦²', 22.7010, 90.3535),
  City('Sylhet', 'à¦¸à¦¿à¦²à§‡à¦Ÿ', 24.8949, 91.8687),
  City('Rangpur', 'à¦°à¦‚à¦ªà§à¦°', 25.7439, 89.2752),
  City('Mymensingh', 'à¦®à¦¯à¦¼à¦®à¦¨à¦¸à¦¿à¦‚à¦¹', 24.7471, 90.4203),
];

const prayerNames = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];
const prayerBn = ['à¦«à¦œà¦°', 'à¦¯à§‹à¦¹à¦°', 'à¦†à¦¸à¦°', 'à¦®à¦¾à¦—à¦°à¦¿à¦¬', 'à¦à¦¶à¦¾'];

double _rad(double d) => d * math.pi / 180;
double _deg(double r) => r * 180 / math.pi;
double _sin(double d) => math.sin(_rad(d));
double _cos(double d) => math.cos(_rad(d));
double _tan(double d) => math.tan(_rad(d));
double _fix(double x, double m) => ((x % m) + m) % m;

double _julian(int y, int m, int d) {
  if (m <= 2) {
    y -= 1;
    m += 12;
  }
  final a = (y / 100).floor();
  final b = 2 - a + (a / 4).floor();
  return (365.25 * (y + 4716)).floor() + (30.6001 * (m + 1)).floor() + d + b - 1524.5;
}

/// Fajr/Isha 18 degrees (Karachi), Hanafi Asr, Bangladesh time (UTC+6).
/// Returns the 5 prayer times in the device's local time.
List<DateTime> timesFor(City c, DateTime day) {
  const tz = 6.0;
  final y = day.year, m = day.month, d = day.day;
  final dd = _julian(y, m, d) - 2451545.0 + 0.25;
  final g = _fix(357.529 + 0.98560028 * dd, 360);
  final q = _fix(280.459 + 0.98564736 * dd, 360);
  final l = _fix(q + 1.915 * _sin(g) + 0.02 * _sin(2 * g), 360);
  final e = 23.439 - 0.00000036 * dd;
  final ra = _fix(_deg(math.atan2(_cos(e) * _sin(l), _cos(l))), 360) / 15;
  final eqt = q / 15 - ra;
  final dec = _deg(math.asin(_sin(e) * _sin(l)));
  final noon = 12 + tz - c.lng / 15 - eqt;
  double t(double a) =>
      _deg(math.acos((-_sin(a) - _sin(dec) * _sin(c.lat)) / (_cos(dec) * _cos(c.lat)))) / 15;
  final asrA = -_deg(math.atan(1 / (2 + _tan((c.lat - dec).abs()))));
  final hours = [noon - t(18), noon + 0.0333, noon + t(asrA), noon + t(0.833), noon + t(18)];
  return [
    for (final h in hours)
      DateTime.utc(y, m, d).add(Duration(milliseconds: ((h - tz) * 3600000).round())).toLocal()
  ];
}
