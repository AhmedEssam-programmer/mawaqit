import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// ميدالية بحلقتين (ذهبية + خضراء) زي ميدالية غلاف المصحف
class Medallion extends StatelessWidget {
  final Widget child;
  final double size;
  const Medallion({super.key, required this.child, this.size = 226});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: AppColors.gold, width: 2),
        boxShadow: const [BoxShadow(color: Color(0x1F0F5240), blurRadius: 18, offset: Offset(0, 6))],
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.green),
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}
