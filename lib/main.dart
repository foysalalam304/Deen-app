import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart';
import 'jamaat.dart';
import 'onboarding.dart';
import 'notification_service.dart';
import 'prayer_service.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  runApp(const DeenApp());
}

class DeenApp extends StatelessWidget {
  const DeenApp({super.key});
  @override
  Widget build(BuildContext c) =>
      MaterialApp(title: 'Deen', theme: appTheme(), debugShowCheckedModeBanner: false, home: const Shell());
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0; // 0 নামায, 1 রেকর্ড, 2 সেটিংস
  int cityIdx = 1; // Chattogram default
  Set<String> done = {};
  bool loaded = false, onboarded = false;
  City get city => cities[cityIdx];

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      setState(() {
        cityIdx = p.getInt('city') ?? 1;
        done = (p.getStringList('done') ?? []).toSet();
        onboarded = p.getBool('onboarded') ?? false;
        loaded = true;
      });
      if (onboarded) NotificationService.scheduleWeek(city);
    });
  }

  Future<void> markDone(int i) async {
    done.add('${dayKey(DateTime.now())}-$i');
    (await SharedPreferences.getInstance()).setStringList('done', done.toList());
    await NotificationService.markDone(i); // stops today's nagging alarms
    setState(() {});
  }

  Future<void> setCity(int i) async {
    (await SharedPreferences.getInstance()).setInt('city', i);
    setState(() => cityIdx = i);
    await NotificationService.scheduleWeek(city);
  }

  Future<void> finishOnboarding(int idx) async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('city', idx);
    await p.setBool('onboarded', true);
    setState(() {
      cityIdx = idx;
      onboarded = true;
    });
    await NotificationService.scheduleWeek(city);
  }

  @override
  Widget build(BuildContext context) {
    if (!loaded) return const Scaffold();
    if (!onboarded) return Onboarding(onFinish: finishOnboarding);
    final pages = [
      HomeScreen(city: city, done: done, onDone: markDone, onTab: (t) => setState(() => tab = t)),
      _record(),
      _settings(),
    ];
    return Scaffold(body: pages[tab], bottomNavigationBar: _nav());
  }

  Widget _nav() {
    const items = [
      (Icons.access_time_rounded, 'নামায'),
      (Icons.bar_chart_rounded, 'রেকর্ড'),
      (Icons.settings_outlined, 'সেটিংস'),
    ];
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: C.brown, borderRadius: BorderRadius.circular(32)),
        child: Row(children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => setState(() => tab = i),
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: tab == i ? C.yellow : Colors.transparent,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(items[i].$1, size: 18, color: tab == i ? C.brown : C.bg),
                    const SizedBox(width: 6),
                    Text(items[i].$2, style: ts(13, c: tab == i ? C.brown : C.bg)),
                  ]),
                ),
              ),
            ),
        ]),
      ),
    );
  }

  Widget _title(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
        child: Text(t, style: ts(26, w: FontWeight.w700)),
      );

  // TODO: restyle to match History screen in the design.
  Widget _record() => SafeArea(
        child: ListView(children: [
          _title('আমার নামায'),
          for (var d = 0; d < 7; d++)
            Builder(builder: (_) {
              final day = DateTime.now().subtract(Duration(days: d));
              return ListTile(
                title: Text(dayKey(day), style: ts(15)),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  for (var i = 0; i < 5; i++)
                    Icon(
                      done.contains('${dayKey(day)}-$i') ? Icons.check_circle : Icons.radio_button_unchecked,
                      size: 20,
                      color: C.brown,
                    ),
                ]),
              );
            }),
        ]),
      );

  // TODO: restyle to match Settings screen in the design.
  Widget _settings() => SafeArea(
        child: ListView(children: [
          _title('সেটিংস'),
          ListTile(
            title: Text('জামাতের সময়', style: ts(16)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (ctx) => Scaffold(
                  body: SafeArea(
                    child: JamaatScreen(
                      city: city,
                      onboarding: false,
                      onBack: () => Navigator.pop(ctx),
                      onDone: () async {
                        Navigator.pop(ctx);
                        await NotificationService.scheduleWeek(city);
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
          ListTile(
            title: Text('অ্যাপটি শেয়ার করুন', style: ts(16)),
            trailing: const Icon(Icons.share_outlined),
            // TODO: replace [APP LINK] with the Play Store link after publishing.
            onTap: () => Share.share('নামায মিস না করতে Deen অ্যাপটি ব্যবহার করুন। সম্পূর্ণ বিনামূল্যে: [APP LINK]'),
          ),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Text('বিভাগ', style: ts(14, c: C.muted))),
          for (var i = 0; i < cities.length; i++)
            RadioListTile<int>(
              value: i,
              groupValue: cityIdx,
              activeColor: C.brown,
              title: Text('${cities[i].bn} (${cities[i].name})', style: ts(16)),
              onChanged: (v) => setCity(v!),
            ),
        ]),
      );
}
