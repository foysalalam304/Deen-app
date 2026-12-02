import 'dart:async';
import 'package:flutter/material.dart';
import 'alert_hadith.dart';
import 'prayer_service.dart';
import 'theme.dart';

String dayKey(DateTime d) => d.toIso8601String().substring(0, 10);

class HomeScreen extends StatefulWidget {
  final City city;
  final Set<String> done;
  final Future<void> Function(int prayer) onDone;
  final void Function(int tab) onTab;
  const HomeScreen({
    super.key,
    required this.city,
    required this.done,
    required this.onDone,
    required this.onTab,
  });
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() => _now = DateTime.now()));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _fmt(DateTime t) => TimeOfDay.fromDateTime(t).format(context);
  String _two(int n) => n.toString().padLeft(2, '0');
  bool _isDone(int i) => widget.done.contains('${dayKey(_now)}-$i');

  @override
  Widget build(BuildContext context) {
    final times = timesFor(widget.city, _now);
    final idx = times.indexWhere((t) => t.isAfter(_now));
    final nextI = idx == -1 ? 0 : idx;
    final nextT = idx == -1 ? timesFor(widget.city, _now.add(const Duration(days: 1)))[0] : times[idx];
    final d = nextT.difference(_now);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('আসসালামু আলাইকুম', style: ts(14, w: FontWeight.w400, c: C.muted)),
                Text(widget.city.bn, style: ts(22, w: FontWeight.w700)),
              ]),
            ),
            _IconBtn(Icons.bar_chart_rounded, 'রেকর্ড', () => widget.onTab(1)),
            const SizedBox(width: 8),
            _IconBtn(Icons.settings_outlined, 'সেটিংস', () => widget.onTab(2)),
          ]),
          const SizedBox(height: 14),
          _arch(nextI, nextT, d),
          const SizedBox(height: 14),
          for (var i = 0; i < 5; i++) ...[
            _pill(i, times[i], isNext: i == nextI),
            const SizedBox(height: 8),
          ],
        ]),
      ),
    );
  }

  Widget _arch(int i, DateTime t, Duration d) => Container(
        height: 330,
        width: double.infinity,
        decoration: const BoxDecoration(
          color: C.purple,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(165),
            topRight: Radius.circular(165),
            bottomLeft: Radius.circular(36),
            bottomRight: Radius.circular(36),
          ),
        ),
        child: Stack(children: [
          const Positioned(top: 38, left: 44, child: Icon(Icons.nightlight_round, color: C.yellow, size: 40)),
          const Positioned(top: 70, right: 50, child: Icon(Icons.star_rounded, color: C.orange, size: 30)),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text('পরের নামায', style: ts(14, c: Colors.white)),
                Text(prayerBn[i], style: ts(56, w: FontWeight.w700, c: Colors.white, h: 1.2)),
                Text(_fmt(t), style: ts(20, c: Colors.white)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(color: C.yellow, borderRadius: BorderRadius.circular(20)),
                  child: Text('${_two(d.inHours)}:${_two(d.inMinutes % 60)}:${_two(d.inSeconds % 60)} বাকি',
                      style: ts(16, w: FontWeight.w700)),
                ),
              ]),
            ),
          ),
        ]),
      );

  Widget _pill(int i, DateTime t, {required bool isNext}) {
    final done = _isDone(i);
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => _sheet(i, t),
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: isNext ? C.yellow : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: isNext ? C.yellow : C.brown, width: 1.5),
        ),
        child: Row(children: [
          Expanded(child: Text(prayerBn[i], style: ts(16))),
          Text(_fmt(t), style: ts(16)),
          SizedBox(
            width: 40,
            child: Align(
              alignment: Alignment.centerRight,
              child: done
                  ? const Icon(Icons.check_rounded, color: C.brown, size: 22)
                  : isNext
                      ? Text('পরের', style: ts(12, w: FontWeight.w700))
                      : null,
            ),
          ),
        ]),
      ),
    );
  }

  Widget _row(String l, String v) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28), border: Border.all(color: C.brown, width: 1.5)),
        child: Row(children: [Expanded(child: Text(l, style: ts(15))), Text(v, style: ts(14))]),
      );

  void _sheet(int i, DateTime t) {
    final h = pickHadith(i);
    showModalBottomSheet(
      context: context,
      backgroundColor: C.bg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(prayerBn[i], style: ts(28, w: FontWeight.w700)),
            Text(_fmt(t), style: ts(16, c: C.muted)),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: C.card,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFE2D6BF), width: 1.5),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('হাদীস', style: ts(12, w: FontWeight.w700, c: C.purple)),
                const SizedBox(height: 6),
                Text(h.text, style: ts(16, h: 1.55)),
                const SizedBox(height: 8),
                Text(h.ref, style: ts(12, w: FontWeight.w400, c: C.muted)),
              ]),
            ),
            const SizedBox(height: 14),
            _row('১৫ মিনিট আগে সতর্কতা', _fmt(t.subtract(const Duration(minutes: 15)))),
            _row('নামাযের সময় অ্যালার্ম', _fmt(t)),
            _row('না পড়লে মনে করান', 'প্রতি ৫ মিনিটে'),
            const SizedBox(height: 6),
            if (!_isDone(i))
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: C.brown, shape: const StadiumBorder()),
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await widget.onDone(i);
                  },
                  child: Text('পড়েছি ✓', style: ts(17, w: FontWeight.w700, c: C.bg)),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _IconBtn(this.icon, this.label, this.onTap);
  @override
  Widget build(BuildContext context) => Semantics(
        label: label,
        button: true,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: C.brown, width: 1.5)),
            child: Icon(icon, color: C.brown, size: 20),
          ),
        ),
      );
}
