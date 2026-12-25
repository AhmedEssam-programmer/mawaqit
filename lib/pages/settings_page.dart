import 'package:flutter/material.dart';

import '../data/countries.dart';
import '../services/notification_service.dart';
import '../services/prayer_settings.dart';
import 'feedback_page.dart';
import '../widgets/notification_permission_button.dart';
class SettingsPage extends StatefulWidget {
  /// بتتنادى بعد أي تغيير عشان الجدولة تتحدث
  final Future<void> Function() onChanged;
  final Country country;
  const SettingsPage({super.key, required this.onChanged, required this.country});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> with WidgetsBindingObserver {
  bool? exact;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkExact();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // لما المستخدم يرجع من صفحة إعدادات النظام نعيد الفحص والجدولة
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkExact().then((_) => widget.onChanged());
    }
  }

  Future<void> _checkExact() async {
    final v = await Notifier.canScheduleExact();
    if (mounted) setState(() => exact = v);
  }

  Future<void> _update(VoidCallback change) async {
    setState(change);
    await PrayerSettings.save();
    await widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final alerts = PrayerSettings.prayerAlerts;
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.notifications_active),
            title: const Text('تنبيه عند دخول وقت الصلاة'),
            subtitle: const Text('الفجر: "الصلاة خير من النوم"'),
            value: alerts,
            onChanged: (v) => _update(() => PrayerSettings.prayerAlerts = v),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.volume_up),
            title: const Text('تشغيل الأذان'),
            subtitle: const Text('صوت الأذان مع التنبيه بدل نغمة الإشعار العادية'),
            value: PrayerSettings.adhanSound,
            onChanged: alerts
                ? (v) => _update(() => PrayerSettings.adhanSound = v)
                : null,
          ),
          const Divider(),
          SwitchListTile(
            secondary: const Icon(Icons.nights_stay),
            title: const Text('تنبيه الإفطار في رمضان'),
            subtitle: const Text('عند أذان المغرب طول أيام الشهر'),
            value: PrayerSettings.iftarAlert,
            onChanged: (v) => _update(() => PrayerSettings.iftarAlert = v),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.music_note),
            title: const Text('صوت الإفطار'),
            subtitle: const Text('صوت مخصص بدل نغمة الإشعار العادية'),
            value: PrayerSettings.iftarSound,
            onChanged: PrayerSettings.iftarAlert
                ? (v) => _update(() => PrayerSettings.iftarSound = v)
                : null,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.play_circle_outline),
            title: const Text('تجربة تنبيه الإفطار'),
            onTap: () => Notifier.showIftarTest(PrayerSettings.iftarSound),
          ),
          ListTile(
            leading: const Icon(Icons.play_circle_outline),
            title: const Text('تجربة تنبيه الفجر'),
            onTap: () => Notifier.showPrayerTest('الفجر', PrayerSettings.adhanSound),
          ),
          ListTile(
            leading: const Icon(Icons.timer_outlined),
            title: const Text('تجربة تنبيه بعد دقيقة'),
            subtitle: const Text('اضغط ثم اقفل التطبيق تماماً وانتظر دقيقة'),
            onTap: () async {
              await Notifier.scheduleTest(const Duration(minutes: 1), PrayerSettings.adhanSound);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('اتجدول بعد دقيقة، اقفل التطبيق وانتظر')),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.play_circle_outline),
            title: const Text('تجربة تنبيه صلاة عادية'),
            onTap: () => Notifier.showPrayerTest('الظهر', PrayerSettings.adhanSound),
          ),

          // ملاحظات: برا أي شرط، فبتظهر دايماً
          const Divider(),
          ListTile(
            leading: const Icon(Icons.feedback_outlined),
            title: const Text('أرسل ملاحظة أو مشكلة'),
            subtitle: const Text('هتوصلنا مباشرة'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => FeedbackPage(country: widget.country),
            )),
          ),

          // الشرط ده بيخص المنبهات الدقيقة بس، وبيختفي لما الصلاحية تتفعّل
          if (exact == false) ...[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.alarm),
              title: const Text('تفعيل المنبهات الدقيقة'),
              subtitle: const Text('من غيرها التنبيه ممكن يتأخر دقائق عن وقت الصلاة'),
              onTap: Notifier.requestExactAlarms,
            ),
          ],
          const NotificationPermissionButton(),
        ],
      ),
    );
  }
}