import 'package:adhan/adhan.dart';
import 'package:timezone/timezone.dart' as tz;

import '../data/countries.dart';

/// حساب مواقيت الصلاة ليوم معيّن لدولة/مدينة معيّنة
Map<String, tz.TZDateTime> timesFor(Country c, DateTime date) {
  final loc = tz.getLocation(c.tz);
  final params = c.method.getParameters();
  params.madhab = c.hanafi ? Madhab.hanafi : Madhab.shafi;
  // الدول الشمالية (فوق خط عرض 48): الفجر والعشاء بيختفوا في الصيف، فنستخدم قاعدة خطوط العرض العالية
  if (c.lat.abs() > 48) params.highLatitudeRule = HighLatitudeRule.twilight_angle;
  final pt = PrayerTimes(
    Coordinates(c.lat, c.lng),
    DateComponents(date.year, date.month, date.day),
    params,
  );
  tz.TZDateTime l(DateTime d) => tz.TZDateTime.from(d.toUtc(), loc);
  return {
    'الفجر': l(pt.fajr),
    'الشروق': l(pt.sunrise),
    'الظهر': l(pt.dhuhr),
    'العصر': l(pt.asr),
    'المغرب': l(pt.maghrib),
    'العشاء': l(pt.isha),
  };
}
