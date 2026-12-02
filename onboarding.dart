import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'jamaat.dart';
import 'notification_service.dart';
import 'prayer_service.dart';
import 'theme.dart';

/// 3 steps: Welcome -> Division + permissions -> Alert settings.
class Onboarding extends StatefulWidget {
  final Future<void> Function(int cityIdx) onFinish;
  const Onboarding({super.key, required this.onFinish});
  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  int step = 0;
  int cityIdx = 1; // Chattogram
  bool notifOk = false, alarmOk = false, battOk = false;
  bool pre = true, nag = true;

  Future<void> _savePrefs() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('pre', pre);
    await p.setBool('nag', nag);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _welcome(),
      _setup(),
      JamaatScreen(
        city: cities[cityIdx],
        onboarding: true,
        onBack: () => setState(() => step = 1),
        onDone: () => setState(() => step = 3),
      ),
      _alerts(),
    ];
    return Scaffold(body: SafeArea(child: pages[step]));
  }

  // ---------- Step 1: Welcome ----------
  Widget _welcome() => _page(children: [
        Container(
          height: 380,
          width: double.infinity,
          decoration: const BoxDecoration(
            color: C.purple,
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(190),
                topRight: Radius.circular(190),
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32)),
          ),
          child: Stack(children: [
            const Positioned(top: 40, left: 44, child: Icon(Icons.nightlight_round, color: C.yellow, size: 44)),
            const Positioned(top: 70, right: 50, child: Icon(Icons.star_rounded, color: C.orange, size: 30)),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 28),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('Deen', style: ts(56, w: FontWeight.w700, c: Colors.white, h: 1.1)),
                  Text('আপনার দৈনন্দিন ইবাদতের সঙ্গী', style: ts(16, c: Colors.white)),
                ]),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        Text('নামায আর কখনো মিস নয়', style: ts(26, w: FontWeight.w700, h: 1.25)),
        const SizedBox(height: 14),
        _row('প্রতি ওয়াক্তে সময়মতো অ্যালার্ট', dot: true),
        const SizedBox(height: 10),
        _row('না পড়া পর্যন্ত বারবার মনে করিয়ে দেয়', dot: true),
        const SizedBox(height: 10),
        _row('সম্পূর্ণ বিনামূল্যে', dot: true),
        const Spacer(),
        _dots(1),
        const SizedBox(height: 14),
        _btn('শুরু করুন', () => setState(() => step = 1)),
      ]);

  // ---------- Step 2: Division + permissions ----------
  Widget _setup() => _page(children: [
        _back(() => setState(() => step = 0)),
        const SizedBox(height: 10),
        _dots(2),
        const SizedBox(height: 14),
        Text('আপনার বিভাগ বেছে নিন', style: ts(24, w: FontWeight.w700)),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (var i = 0; i < cities.length; i++)
            GestureDetector(
              onTap: () => setState(() => cityIdx = i),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: i == cityIdx ? C.yellow : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: i == cityIdx ? C.yellow : C.brown, width: 1.5),
                ),
                child: Text('${cities[i].bn} (${cities[i].name})', style: ts(13)),
              ),
            ),
        ]),
        const SizedBox(height: 6),
        Text('নামাযের সময় আপনার বিভাগ অনুযায়ী হিসাব হবে।', style: ts(13, w: FontWeight.w400, c: C.muted)),
        const SizedBox(height: 14),
        _perm('নোটিফিকেশন চালু করুন', notifOk, () async {
          final ok = await NotificationService.requestNotifications();
          setState(() => notifOk = ok);
        }),
        const SizedBox(height: 10),
        _perm('সঠিক সময়ে অ্যালার্ম (Exact alarm)', alarmOk, () async {
          await NotificationService.requestExactAlarm();
          setState(() => alarmOk = true);
        }),
        const SizedBox(height: 10),
        _perm('ব্যাটারি অপটিমাইজেশন বন্ধ করুন', battOk, () async {
          final s = await Permission.ignoreBatteryOptimizations.request();
          setState(() => battOk = s.isGranted);
        }),
        const SizedBox(height: 8),
        Text(
          'কিছু ফোনে (Xiaomi, Oppo, Vivo ইত্যাদি) ব্যাটারি সেভার অ্যাপ বন্ধ করে দেয়। এটি বন্ধ না করলে অ্যালার্ম নাও বাজতে পারে।',
          style: ts(12, w: FontWeight.w400, c: C.muted, h: 1.5),
        ),
        const Spacer(),
        _btn('চালিয়ে যান', () => setState(() => step = 2)),
      ]);

  // ---------- Step 3: Alert settings ----------
  Widget _alerts() => _page(children: [
        _back(() => setState(() => step = 2)),
        const SizedBox(height: 10),
        _dots(4),
        const SizedBox(height: 14),
        Text('অ্যালার্ট সেটিংস', style: ts(26, w: FontWeight.w700)),
        const SizedBox(height: 14),
        _toggle('জামাতের আগে সতর্কতা', pre, (v) => setState(() => pre = v)),
        const SizedBox(height: 10),
        _toggle('না পড়লে প্রতি ৫ মিনিটে মনে করান (সর্বোচ্চ ৩০ মিনিট)', nag, (v) => setState(() => nag = v)),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: C.purple, borderRadius: BorderRadius.circular(24)),
          child: Text('নামায মিস হলে আপনাকে মনে করানোই এই অ্যালার্মের উদ্দেশ্য।',
              style: ts(14, w: FontWeight.w400, c: Colors.white, h: 1.5)),
        ),
        const Spacer(),
        _btn('শেষ করুন', () async {
          await _savePrefs();
          await widget.onFinish(cityIdx);
        }),
      ]);

  // ---------- shared pieces ----------
  Widget _page({required List<Widget> children}) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
      );

  Widget _back(VoidCallback onTap) => Semantics(
        label: 'Back',
        button: true,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: C.brown, width: 1.5)),
            child: const Icon(Icons.chevron_left_rounded, color: C.brown),
          ),
        ),
      );

  Widget _dots(int active) => Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var i = 1; i <= 4; i++)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == active ? 28 : 8,
            height: 8,
            decoration: BoxDecoration(
                color: i == active ? C.brown : const Color(0xFFC9BBA3), borderRadius: BorderRadius.circular(4)),
          ),
      ]);

  Widget _btn(String t, VoidCallback onTap) => SizedBox(
        width: double.infinity,
        height: 56,
        child: FilledButton(
          style: FilledButton.styleFrom(backgroundColor: C.brown, shape: const StadiumBorder()),
          onPressed: onTap,
          child: Text(t, style: ts(17, w: FontWeight.w700, c: C.bg)),
        ),
      );

  Widget _row(String t, {bool dot = false}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), border: Border.all(color: C.brown, width: 1.5)),
        child: Row(children: [
          Expanded(child: Text(t, style: ts(15))),
          if (dot) Container(width: 12, height: 12, decoration: const BoxDecoration(color: C.orange, shape: BoxShape.circle)),
        ]),
      );

  Widget _perm(String t, bool ok, VoidCallback onTap) => InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: ok ? C.yellow : Colors.transparent,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: ok ? C.yellow : C.brown, width: 1.5),
          ),
          child: Row(children: [
            Expanded(child: Text(t, style: ts(15))),
            Icon(ok ? Icons.check_rounded : Icons.chevron_right_rounded, color: C.brown),
          ]),
        ),
      );

  Widget _toggle(String t, bool v, ValueChanged<bool> onChanged) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 6, 12, 6),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), border: Border.all(color: C.brown, width: 1.5)),
        child: Row(children: [
          Expanded(child: Text(t, style: ts(15, h: 1.35))),
          Switch(
            value: v,
            onChanged: onChanged,
            thumbColor: WidgetStateProperty.all(C.brown),
            trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? C.yellow : Colors.transparent),
            trackOutlineColor: WidgetStateProperty.all(C.brown),
          ),
        ]),
      );
}
