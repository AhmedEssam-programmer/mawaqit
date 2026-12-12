import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;

import '../core/app_theme.dart';
import '../core/date_utils.dart';
import '../core/formatters.dart';
import '../data/countries.dart';
import '../services/prayer_service.dart';
import '../widgets/medallion.dart';

class PrayerTab extends StatelessWidget {
  final Country country;
  final ValueNotifier<tz.TZDateTime> clock;
  const PrayerTab({super.key, required this.country, required this.clock});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<tz.TZDateTime>(
      valueListenable: clock,
      builder: (context, now, _) {
        final today = timesFor(country, now);
        String? nextName;
        tz.TZDateTime? nextTime;
        for (final e in today.entries) {
          if (e.value.isAfter(now)) { nextName = e.key; nextTime = e.value; break; }
        }
        if (nextTime == null) {
          final tomorrow = timesFor(country, addDays(now, 1));
          nextName = 'الفجر';
          nextTime = tomorrow['الفجر'];
        }
        final h = hijriOf(now);

        return ListView(
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
          children: [
            Center(
              child: Text(
                '${h.hDay} ${h.longMonthName} ${h.hYear} هـ  •  ${now.day}/${now.month}/${now.year} م',
                style: const TextStyle(color: AppColors.muted, fontSize: 15),
              ),
            ),
            const SizedBox(height: 14),
            Center(
              child: Medallion(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('الصلاة القادمة',
                        style: TextStyle(color: AppColors.muted, fontSize: 14)),
                    Text(nextName!, style: AppTheme.title(44)),
                    Text(
                      fmtDur(nextTime!.difference(now)),
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: AppColors.greenDark,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(fmtTime(nextTime!),
                        style: const TextStyle(color: AppColors.muted, fontSize: 14)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            for (final e in today.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _PrayerRow(name: e.key, time: fmtTime(e.value), next: e.key == nextName),
              ),
          ],
        );
      },
    );
  }
}

class _PrayerRow extends StatelessWidget {
  final String name, time;
  final bool next;
  const _PrayerRow({required this.name, required this.time, required this.next});

  @override
  Widget build(BuildContext context) {
    final fg = next ? AppColors.ivory : AppColors.greenDark;
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: next ? AppColors.green : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: next ? null : Border.all(color: AppColors.goldSoft),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: fg)),
          Text(
            time,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: fg,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
