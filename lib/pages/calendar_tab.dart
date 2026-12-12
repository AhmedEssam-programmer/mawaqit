import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/date_utils.dart';
import '../widgets/parchment_card.dart';

class CalendarTab extends StatelessWidget {
  final DateTime day; // اليوم الميلادي (بتوقيت الدولة المختارة)
  final int adjust;
  final ValueChanged<int> onAdjust;
  const CalendarTab({super.key, required this.day, required this.adjust, required this.onAdjust});

  static const days = ['س', 'ح', 'ن', 'ث', 'ر', 'خ', 'ج']; // السبت أولاً

  @override
  Widget build(BuildContext context) {
    final h = hijriOf(day);
    final first = gregorianOfHijri(h.hYear, h.hMonth, 1);
    final offset = (first.weekday + 1) % 7; // Sat=6 → 0
    final len = h.lengthOfMonth;

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
      children: [
        Center(child: Text('${h.longMonthName} ${h.hYear} هـ', style: AppTheme.title(32))),
        Center(
          child: Text('الموافق ${day.day}/${day.month}/${day.year} م',
              style: const TextStyle(color: AppColors.muted)),
        ),
        const SizedBox(height: 14),
        ParchmentCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Row(
            children: [
              const Expanded(child: Text('تعديل التاريخ الهجري')),
              IconButton(
                color: AppColors.green,
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: adjust > -2 ? () => onAdjust(adjust - 1) : null,
              ),
              SizedBox(
                width: 64,
                child: Center(
                  child: Text(adjust == 0 ? 'بدون' : '${adjust > 0 ? '+' : ''}$adjust يوم',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              IconButton(
                color: AppColors.green,
                icon: const Icon(Icons.add_circle_outline),
                onPressed: adjust < 2 ? () => onAdjust(adjust + 1) : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final d in days)
              Expanded(
                child: Center(
                  child: Text(d,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, color: AppColors.green, fontSize: 15)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 7,
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (int i = 0; i < offset; i++) const SizedBox(),
            for (int d = 1; d <= len; d++) _cell(d, d == h.hDay),
          ],
        ),
      ],
    );
  }

  Widget _cell(int d, bool today) {
    return Container(
      decoration: BoxDecoration(
        color: today ? AppColors.green : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: today ? null : Border.all(color: AppColors.goldSoft),
      ),
      alignment: Alignment.center,
      child: Text(
        '$d',
        style: TextStyle(
          fontWeight: today ? FontWeight.bold : FontWeight.w600,
          color: today ? AppColors.ivory : AppColors.greenDark,
        ),
      ),
    );
  }
}
