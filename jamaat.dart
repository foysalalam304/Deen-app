import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'prayer_service.dart';
import 'theme.dart';

/// Jamaat settings stored in SharedPreferences:
///  jamaat_on (bool), jamaat_offset (minutes before jamaat), jamaat_0..4 (minutes since midnight)
/// If the user hasn't set a time, default = adhan + 15 minutes.
class JamaatPrefs {
  static Future<int> offset() async =>
      (await SharedPreferences.getInstance()).getInt('jamaat_offset') ?? 30;

  /// Jamaat time per prayer for [day]; null when jamaat alerts are off.
  static Future<List<DateTime?>> timesFor(DateTime day, List<DateTime> adhan) async {
    final p = await SharedPreferences.getInstance();
    if (!(p.getBool('jamaat_on') ?? true)) return List<DateTime?>.filled(5, null);
    return [
      for (var i = 0; i < 5; i++)
        () {
          final m = p.getInt('jamaat_$i');
          if (m == null) return adhan[i].add(const Duration(minutes: 15));
          return DateTime(day.year, day.month, day.day, m ~/ 60, m % 60);
        }()
    ];
  }
}

/// Used both in onboarding (step 3) and in Settings.
class JamaatScreen extends StatefulWidget {
  final City city;
  final bool onboarding;
  final VoidCallback onBack;
  final VoidCallback onDone;
  const JamaatScreen({
    super.key,
    required this.city,
    required this.onboarding,
    required this.onBack,
    required this.onDone,
  });
  @override
  State<JamaatScreen> createState() => _JamaatScreenState();
}

class _JamaatScreenState extends State<JamaatScreen> {
  bool on = true;
  int offset = 30;
  final List<int?> mins = List<int?>.filled(5, null);
  late final List<DateTime> adhan = timesFor(widget.city, DateTime.now());

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) => setState(() {
          on = p.getBool('jamaat_on') ?? true;
          offset = p.getInt('jamaat_offset') ?? 30;
          for (var i = 0; i < 5; i++) {
            mins[i] = p.getInt('jamaat_$i');
          }
        }));
  }

  TimeOfDay _current(int i) {
    final m = mins[i];
    if (m != null) return TimeOfDay(hour: m ~/ 60, minute: m % 60);
    return TimeOfDay.fromDateTime(adhan[i].add(const Duration(minutes: 15)));
  }

  Future<void> _pick(int i) async {
    final t = await showTimePicker(context: context, initialTime: _current(i));
    if (t != null) setState(() => mins[i] = t.hour * 60 + t.minute);
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('jamaat_on', on);
    await p.setInt('jamaat_offset', offset);
    for (var i = 0; i < 5; i++) {
      final m = mins[i];
      if (m != null) await p.setInt('jamaat_$i', m);
    }
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
        Row(children: [
          InkWell(
            customBorder: const CircleBorder(),
            onTap: widget.onBack,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: C.brown, width: 1.5)),
              child: const Icon(Icons.chevron_left_rounded, color: C.brown),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(widget.onboarding ? 'জামাতের সময় দিন' : 'জামাতের সময়', style: ts(24, w: FontWeight.w700))),
        ]),
        const SizedBox(height: 16),
        _box(Row(children: [
          Expanded(child: Text('আমি জামাতে নামায পড়ি', style: ts(15))),
          Switch(
            value: on,
            onChanged: (v) => setState(() => on = v),
            thumbColor: WidgetStateProperty.all(C.brown),
            trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? C.yellow : Colors.transparent),
            trackOutlineColor: WidgetStateProperty.all(C.brown),
          ),
        ])),
        if (on) ...[
          const SizedBox(height: 14),
          Text('জামাতের কত মিনিট আগে মনে করাব?', style: ts(13, c: C.muted)),
          const SizedBox(height: 8),
          Row(children: [
            for (final m in [15, 30, 45]) ...[
              GestureDetector(
                onTap: () => setState(() => offset = m),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                  decoration: BoxDecoration(
                    color: offset == m ? C.yellow : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: offset == m ? C.yellow : C.brown, width: 1.5),
                  ),
                  child: Text('$m মিনিট', style: ts(14)),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ]),
          const SizedBox(height: 14),
          for (var i = 0; i < 5; i++) ...[
            _box(Row(children: [
              Expanded(child: Text(prayerBn[i], style: ts(16))),
              InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => _pick(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(color: C.yellow, borderRadius: BorderRadius.circular(18)),
                  child: Text(_current(i).format(context), style: ts(15)),
                ),
              ),
            ])),
            const SizedBox(height: 10),
          ],
        ],
        const SizedBox(height: 6),
        Text('আপনার মসজিদে জামাত কখন হয় সেটি দিন। মসজিদে সময় বদলালে এখানে বদলে নিন।', style: ts(12, w: FontWeight.w400, c: C.muted, h: 1.5)),
        const SizedBox(height: 14),
        SizedBox(
          height: 56,
          child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.brown, shape: const StadiumBorder()),
            onPressed: _save,
            child: Text(widget.onboarding ? 'চালিয়ে যান' : 'সংরক্ষণ করুন', style: ts(17, w: FontWeight.w700, c: C.bg)),
          ),
        ),
        if (widget.onboarding)
          TextButton(onPressed: widget.onDone, child: Text('পরে ঠিক করব', style: ts(14))),
      ]);

  Widget _box(Widget child) => Container(
        padding: const EdgeInsets.fromLTRB(20, 6, 10, 6),
        constraints: const BoxConstraints(minHeight: 52),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), border: Border.all(color: C.brown, width: 1.5)),
        alignment: Alignment.centerLeft,
        child: child,
      );
}
