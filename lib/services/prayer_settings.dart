import 'package:shared_preferences/shared_preferences.dart';

/// إعدادات تنبيهات الصلاة (بتتحفظ على الجهاز)
class PrayerSettings {
  /// تنبيه عند دخول وقت كل صلاة
  static bool prayerAlerts = true;

  /// تشغيل صوت الأذان مع التنبيه (بدل نغمة الإشعار العادية)
  static bool adhanSound = false;

  /// تنبيه الإفطار عند أذان المغرب في أيام رمضان
  static bool iftarAlert = true;

  /// صوت مخصص لتنبيه الإفطار (بدل نغمة الإشعار العادية)
  static bool iftarSound = true;

  static Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    prayerAlerts = p.getBool('prayer_alerts') ?? true;
    adhanSound = p.getBool('adhan_sound') ?? false;
    iftarAlert = p.getBool('iftar_alert') ?? true;
    iftarSound = p.getBool('iftar_sound') ?? true;
  }

  static Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('prayer_alerts', prayerAlerts);
    await p.setBool('adhan_sound', adhanSound);
    await p.setBool('iftar_alert', iftarAlert);
    await p.setBool('iftar_sound', iftarSound);
  }
}
