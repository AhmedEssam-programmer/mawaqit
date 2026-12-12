import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import '../core/app_theme.dart';
import '../core/date_utils.dart';
import '../data/countries.dart';
import '../services/notification_service.dart';
import '../services/prayer_alerts.dart';
import '../services/prayer_service.dart';
import '../services/prayer_settings.dart';
import '../services/time_service.dart';
import '../widgets/country_picker.dart';
import '../widgets/mushaf_background.dart';
import 'calendar_tab.dart';
import 'prayer_tab.dart';
import 'ramadan_tab.dart';
import 'settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Country country = countries.first;
  int tab = 0;
  Timer? timer;
  Timer? syncTimer;
  bool synced = false;

  // الساعة بتتحدث كل ثانية، لكن بس العدّادات هي اللي بتسمع لها
  late final ValueNotifier<tz.TZDateTime> clock;
  // اليوم الحالي: الشاشات الثقيلة (التقويم والإمساكية) بتتبني بس لما اليوم يتغير
  late DateTime day;

  @override
  void initState() {
    super.initState();
    final n = nowIn(country);
    clock = ValueNotifier(n);
    day = DateTime(n.year, n.month, n.day);
    _loadPrefs();
    timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    syncTimer = Timer.periodic(const Duration(minutes: 10), (_) => _syncTime());
  }

  void _tick() {
    final n = nowIn(country);
    clock.value = n;
    final d = DateTime(n.year, n.month, n.day);
    if (d != day) {
      setState(() => day = d);
      _scheduleAlerts(); // نجدد جدول الأيام الجاية
    }
  }

  Future<void> _loadPrefs() async {
    final p = await SharedPreferences.getInstance();
    final saved = p.getString('country');
    final found = countries.where((c) => c.key == saved);
    HijriSettings.adjust = p.getInt('hijri_adjust') ?? 0;
    await PrayerSettings.load();
    if (!await Notifier.canScheduleExact()) {
      final shown = p.getBool('exact_prompt_shown') ?? false;
      if (!shown && mounted) {
        await p.setBool('exact_prompt_shown', true);
        final go = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('تفعيل المنبهات الدقيقة'),
            content: const Text(
                'عشان التنبيه يوصل في وقت الصلاة بالظبط من غير تأخير، فعّل "المنبهات والتذكيرات" للتطبيق.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('لاحقاً')),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('تفعيل')),
            ],
          ),
        );
        if (go == true) await Notifier.requestExactAlarms();
      }
    }
    if (found.isNotEmpty) country = found.first;
    if (mounted) {
      setState(() {});
      _tick();
    }
    await _syncTime();
  }

  /// مزامنة الوقت مع الإنترنت، ثم إعادة جدولة التنبيه على أساس الوقت الصح
  Future<void> _syncTime() async {
    await TimeService.sync();
    if (!mounted) return;
    setState(() => synced = TimeService.synced);
    _tick();
    await _scheduleAlerts();
  }

  /// جدولة كل التنبيهات: رمضان + مواقيت الصلاة
  Future<void> _scheduleAlerts({bool force = false}) async {
    await _scheduleRamadanAlert();
    await PrayerAlerts.reschedule(country, force: force);
  }

  Future<void> _setAdjust(int v) async {
    HijriSettings.adjust = v.clamp(-2, 2);
    setState(() {});
    final p = await SharedPreferences.getInstance();
    await p.setInt('hijri_adjust', HijriSettings.adjust);
    await _scheduleRamadanAlert();
  }

  /// جدولة تنبيه "رمضان كريم" ليلة أول رمضان بعد العشاء حسب دولة المستخدم
  Future<void> _scheduleRamadanAlert() async {
    final n = nowIn(country);
    final h = hijriOf(n);
    final year = h.hMonth > 8 ? h.hYear + 1 : h.hYear;

    tz.TZDateTime eve(int y) {
      final first = gregorianOfHijri(y, 9, 1);
      return timesFor(country, addDays(first, -1))['العشاء']!;
    }

    var when = eve(year);
    if (when.isBefore(n)) when = eve(year + 1);
    // المنبّه بيشتغل بساعة الجهاز، فنعوّض فرقها عن الوقت الصحيح
    await Notifier.scheduleRamadan(when.subtract(TimeService.offset));
  }

  Future<void> _pickCountry() async {
    final c = await showModalBottomSheet<Country>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => CountryPicker(selected: country),
    );
    if (c == null) return;
    final p = await SharedPreferences.getInstance();
    await p.setString('country', c.key);
    setState(() { country = c; });
    _tick();
    await _scheduleAlerts();
  }

  @override
  void dispose() {
    timer?.cancel();
    syncTimer?.cancel();
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      PrayerTab(country: country, clock: clock),
      CalendarTab(day: day, adjust: HijriSettings.adjust, onAdjust: _setAdjust),
      RamadanTab(country: country, clock: clock, day: day),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('مواقيت الصلاة'),
        actions: [
          Tooltip(
            message: synced ? 'الوقت مضبوط من الإنترنت' : 'الوقت من ساعة الجهاز',
            child: Icon(synced ? Icons.cloud_done : Icons.cloud_off,
                size: 20, color: AppColors.muted),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'الإعدادات',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => SettingsPage(
                country: country,
                onChanged: () => _scheduleAlerts(force: true),
              ),
            )),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: OutlinedButton.icon(
              onPressed: _pickCountry,
              icon: const Icon(Icons.location_on_outlined, size: 18),
              label: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 110),
                child: Text(country.city, overflow: TextOverflow.ellipsis),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.green,
                backgroundColor: Colors.white,
                side: const BorderSide(color: AppColors.gold),
                shape: const StadiumBorder(),
                minimumSize: const Size(0, 44),
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: MushafBackground(child: pages[tab]),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.goldSoft)),
        ),
        child: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.access_time), label: 'الصلاة'),
            NavigationDestination(icon: Icon(Icons.calendar_month), label: 'التقويم'),
            NavigationDestination(icon: Icon(Icons.nights_stay), label: 'رمضان'),
          ],
        ),
      ),
    );
  }
}
