import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:timezone/timezone.dart' as tz;

import '../core/app_theme.dart';
import '../core/date_utils.dart';
import '../core/formatters.dart';
import '../data/countries.dart';
import '../services/notification_service.dart';
import '../services/prayer_service.dart';
import '../widgets/parchment_card.dart';

class RamadanTab extends StatelessWidget {
  final Country country;
  final ValueNotifier<tz.TZDateTime> clock;
  final DateTime day;
  const RamadanTab({super.key, required this.country, required this.clock, required this.day});

  @override
  Widget build(BuildContext context) {
    final h = hijriOf(day);
    final inRamadan = h.hMonth == 9;
    final year = h.hMonth > 9 ? h.hYear + 1 : h.hYear;
    final start = gregorianOfHijri(year, 9, 1);

    // الجزء الثقيل (30 يوم) بيتبني مرة واحدة، مش كل ثانية
    final table = <Widget>[
      for (int i = 0; i < 30; i++)
        _row(addDays(start, i), i + 1, inRamadan && h.hDay == i + 1),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
      children: [
        ValueListenableBuilder<tz.TZDateTime>(
          valueListenable: clock,
          builder: (context, now, _) => _header(now, h, inRamadan, year, start),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: Notifier.showNow,
          icon: const Icon(Icons.volume_up),
          label: const Text('تجربة تنبيه رمضان كريم'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.green,
            side: const BorderSide(color: AppColors.gold),
            shape: const StadiumBorder(),
            minimumSize: const Size(0, 44),
          ),
        ),
        const SizedBox(height: 14),
        Text('إمساكية رمضان', style: AppTheme.title(22)),
        const SizedBox(height: 8),
        ...table,
        const SizedBox(height: 8),
        const Text(
          'ملاحظة: بداية رمضان محسوبة فلكياً وقد تختلف يوماً حسب رؤية الهلال في بلدك. '
          'استخدم "تعديل التاريخ الهجري" في تبويب التقويم لمطابقتها.',
          style: TextStyle(fontSize: 12, color: AppColors.muted),
        ),
      ],
    );
  }

  Widget _header(tz.TZDateTime now, HijriCalendar h, bool inRamadan, int year, DateTime start) {
    if (inRamadan) {
      final t = timesFor(country, now);
      final iftar = t['المغرب']!;
      final fajr = t['الفجر']!;
      final fasting = now.isAfter(fajr) && now.isBefore(iftar);
      return ParchmentCard(
        doubleBorder: true,
        padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
        child: SizedBox(
          width: double.infinity,
          child: Column(children: [
            Text('اليوم ${h.hDay} من رمضان $year هـ', style: AppTheme.title(26)),
            const SizedBox(height: 10),
            Text(fasting ? 'المتبقي على الإفطار' : 'الإفطار اليوم الساعة ${fmtTime(iftar)}',
                style: const TextStyle(fontSize: 16, color: AppColors.muted)),
            if (fasting)
              Text(fmtDur(iftar.difference(now)),
                  style: const TextStyle(
                      fontSize: 44, fontWeight: FontWeight.bold, color: AppColors.green)),
            const SizedBox(height: 8),
            Text('الإمساك ${fmtTime(fajr)}  •  الإفطار ${fmtTime(iftar)}',
                style: const TextStyle(color: AppColors.muted)),
          ]),
        ),
      );
    }
    // الأيام المتبقية بالتقويم (مش بالساعات) عشان الساعة الصيفية ما تنقّص يوم
    final left = daysBetween(now, start);
    return ParchmentCard(
      doubleBorder: true,
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
      child: SizedBox(
        width: double.infinity,
        child: Column(children: [
          Text('رمضان $year هـ', style: AppTheme.title(28)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('$left',
                  style: const TextStyle(
                      fontSize: 60, fontWeight: FontWeight.bold, color: AppColors.green)),
              const SizedBox(width: 8),
              const Text('يوم', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
            ],
          ),
          Text('بداية تقريبية: ${start.day}/${start.month}/${start.year} م',
              style: const TextStyle(color: AppColors.muted)),
        ]),
      ),
    );
  }

  Widget _row(DateTime date, int day, bool today) {
    final t = timesFor(country, date);
    final fg = today ? AppColors.ivory : AppColors.greenDark;
    final sub = today ? AppColors.goldSoft : AppColors.muted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: today ? AppColors.green : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: today ? null : Border.all(color: AppColors.goldSoft),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: today ? AppColors.gold : AppColors.green,
              ),
              child: Text('$day',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: today ? AppColors.greenDark : AppColors.ivory)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${date.day}/${date.month}/${date.year}',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: fg)),
                  Text('الإمساك ${fmtTime(t['الفجر']!)}',
                      style: TextStyle(fontSize: 13, color: sub)),
                ],
              ),
            ),
            Text('الإفطار ${fmtTime(t['المغرب']!)}',
                style: TextStyle(fontWeight: FontWeight.bold, color: fg)),
          ],
        ),
      ),
    );
  }
}
