import 'package:hijri/hijri_calendar.dart';
import 'package:timezone/timezone.dart' as tz;

import '../data/countries.dart';
import '../services/time_service.dart';

/// الوقت الحالي بتوقيت دولة معيّنة، من مصدر الوقت الموثوق (الإنترنت) مش ساعة الجهاز
tz.TZDateTime nowIn(Country c) =>
    tz.TZDateTime.from(TimeService.nowUtc(), tz.getLocation(c.tz));

/// تعديل يدوي للتاريخ الهجري (-2 .. +2) لمطابقة الرؤية المحلية
class HijriSettings {
  static int adjust = 0;
}

/// إضافة أيام بحساب التقويم (مش بالساعات) عشان التوقيت الصيفي/الشتوي ما يلخبطش اليوم
DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// عدد الأيام بين تاريخين بالتقويم (بدون تأثير الساعة الصيفية)
int daysBetween(DateTime a, DateTime b) =>
    DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

HijriCalendar hijriOf(DateTime d) {
  final x = addDays(d, HijriSettings.adjust);
  return HijriCalendar.fromDate(DateTime(x.year, x.month, x.day));
}

/// تاريخ ميلادي فعلي ليوم هجري (مع مراعاة التعديل اليدوي)
DateTime gregorianOfHijri(int y, int m, int d) {
  final g = HijriCalendar().hijriToGregorian(y, m, d);
  return addDays(DateTime(g.year, g.month, g.day), -HijriSettings.adjust);
}
