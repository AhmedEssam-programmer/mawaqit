import '../core/date_utils.dart';
import '../data/countries.dart';
import 'notification_service.dart';
import 'prayer_service.dart';
import 'prayer_settings.dart';
import 'time_service.dart';

/// جدولة تنبيهات الصلاة والإفطار للأيام الجاية (بتتجدد كل يوم وعند تغيير الدولة أو الإعدادات)
class PrayerAlerts {
  static const _days = 7;
  static const _prayers = ['الفجر', 'الظهر', 'العصر', 'المغرب', 'العشاء'];

  static String? _lastKey;

  static Future<void> reschedule(Country c, {bool force = false}) async {
    final now = nowIn(c);

    // لو مفيش حاجة اتغيرت ما نعيدش الجدولة (دي بتتنادى كل 10 دقايق مع مزامنة الوقت)
    final key = '${c.key}|${PrayerSettings.prayerAlerts}|${PrayerSettings.adhanSound}'
        '|${PrayerSettings.iftarAlert}|${PrayerSettings.iftarSound}'
        '|${now.year}-${now.month}-${now.day}|${TimeService.offset.inSeconds ~/ 30}'
        '|${HijriSettings.adjust}';
    if (!force && key == _lastKey) return;
    _lastKey = key;

    await Notifier.cancelPrayerAlerts();
    if (!PrayerSettings.prayerAlerts && !PrayerSettings.iftarAlert) return;

    final exact = await Notifier.canScheduleExact();

    for (int d = 0; d < _days; d++) {
      final date = addDays(now, d);
      final times = timesFor(c, date);
      final isRamadan = hijriOf(date).hMonth == 9;

      for (int i = 0; i < _prayers.length; i++) {
        final name = _prayers[i];
        final t = times[name]!;
        if (!t.isAfter(now)) continue;

        // المنبّه بيشتغل بساعة الجهاز، فنعوّض فرقها عن الوقت الصحيح
        final when = t.subtract(TimeService.offset);
        final slot = d * 10 + i;

        if (name == 'المغرب' && isRamadan && PrayerSettings.iftarAlert) {
          // في رمضان تنبيه الإفطار بيحل محل تنبيه المغرب العادي (عشان ما يجيش تنبيهين)
          await Notifier.scheduleIftar(
            slot: slot,
            when: when,
            customSound: PrayerSettings.iftarSound,
            exact: exact,
          );
        } else if (PrayerSettings.prayerAlerts) {
          await Notifier.schedulePrayer(
            slot: slot,
            prayer: name,
            when: when,
            adhan: PrayerSettings.adhanSound,
            exact: exact,
          );
        }
      }
    }
  }
}
