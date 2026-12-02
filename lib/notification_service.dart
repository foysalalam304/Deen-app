import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:shared_preferences/shared_preferences.dart';
import 'alert_hadith.dart';
import 'jamaat.dart';
import 'prayer_service.dart';

/// Special alert plan for every prayer:
///  slot 0: 15 min before (reminder)
///  slot 1: at prayer time (loud alarm)
///  slot 2..6: nag every 5 min (+5..+25) until user taps "Porechi"
class NotificationService {
  static final _n = FlutterLocalNotificationsPlugin();
  static const _offsets = [-15, 0, 5, 10, 15, 20, 25]; // minutes

  static Future<void> init() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation(await FlutterTimezone.getLocalTimezone()));
    await _n.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    ));
  }

  /// Called from onboarding (not at app start).
  static Future<bool> requestNotifications() async {
    final android = _n.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? true;
  }

  static Future<void> requestExactAlarm() async {
    final android = _n.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestExactAlarmsPermission();
  }

  static int _id(int dayIndex, int prayer, int slot) =>
      dayIndex * 100 + prayer * 10 + slot;

  /// Schedule the next 7 days. Call on app start and once a day.
  static Future<void> scheduleWeek(City city) async {
    await _n.cancelAll();
    final prefs = await SharedPreferences.getInstance();
    final pre = prefs.getBool('pre') ?? true; // 15 min before
    final nag = prefs.getBool('nag') ?? true; // repeat every 5 min
    final jOffset = await JamaatPrefs.offset();
    final now = DateTime.now();
    for (var d = 0; d < 7; d++) {
      final times = timesFor(city, now.add(Duration(days: d)));
      final jt = await JamaatPrefs.timesFor(now.add(Duration(days: d)), times);
      for (var p = 0; p < 5; p++) {
        for (var s = 0; s < _offsets.length; s++) {
          final j = s == 0 ? jt[p] : null; // jamaat time, if set
          final when = j != null
              ? j.subtract(Duration(minutes: jOffset))
              : times[p].add(Duration(minutes: _offsets[s]));
          if (when.isBefore(now)) continue;
          if (s == 0 && !pre) continue;
          if (s >= 2 && !nag) continue;
          final name = prayerNames[p];
          final h = pickHadith(p);
          final title = s == 0
              ? j != null ? '${prayerBn[p]} জামাতের $jOffset মিনিট আগে' : '$name namaz 15 minute pore'
              : s == 1
                  ? '$name er somoy hoyeche'
                  : '⏰ $name namaz porenni? Ekhoni porun!';
          await _n.zonedSchedule(
            _id(d, p, s),
            title,
            '${h.text}\n— ${h.ref}',
            tz.TZDateTime.from(when, tz.local),
            NotificationDetails(
              android: AndroidNotificationDetails(
                'namaz_alarm', 'Namaz Alarm',
                styleInformation: BigTextStyleInformation('${h.text}\n— ${h.ref}'),
                importance: Importance.max,
                priority: Priority.high,
                playSound: true,
                enableVibration: true,
                category: AndroidNotificationCategory.alarm,
                fullScreenIntent: true,
              ),
              iOS: const DarwinNotificationDetails(
                  presentSound: true, interruptionLevel: InterruptionLevel.timeSensitive),
            ),
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
          );
        }
      }
    }
  }

  /// User prayed: cancel today's remaining nags for that prayer.
  static Future<void> markDone(int prayer) async {
    for (var s = 1; s < _offsets.length; s++) {
      await _n.cancel(_id(0, prayer, s));
    }
  }
}
