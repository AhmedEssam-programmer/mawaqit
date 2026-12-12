import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// كارت أبيض بحافة ذهبية رفيعة (أو إطار مزدوج للكروت المهمة)
class ParchmentCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final bool doubleBorder;

  const ParchmentCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.doubleBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    final inner = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(doubleBorder ? 16 : 14),
        border: Border.all(color: doubleBorder ? AppColors.green : AppColors.goldSoft),
      ),
      child: child,
    );
    if (!doubleBorder) return inner;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold, width: 1.5),
      ),
      child: inner,
    );
  }
}
