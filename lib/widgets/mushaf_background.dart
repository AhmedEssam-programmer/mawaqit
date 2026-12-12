import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// خلفية ورق المصحف: نقط زخرفية خفيفة + إطار ذهبي رفيع
class MushafBackground extends StatelessWidget {
  final Widget child;
  const MushafBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DotsPainter(),
      foregroundPainter: _FramePainter(),
      child: child,
    );
  }
}

class _DotsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.green.withAlpha(26)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final points = <Offset>[];
    for (double y = 13; y < size.height; y += 26) {
      for (double x = 13; x < size.width; x += 26) {
        points.add(Offset(x, y));
      }
    }
    canvas.drawPoints(PointMode.points, points, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _FramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final outer = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = AppColors.gold;
    final inner = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = AppColors.goldSoft;
    canvas.drawRect(Rect.fromLTWH(6, 6, size.width - 12, size.height - 12), outer);
    canvas.drawRect(Rect.fromLTWH(10, 10, size.width - 20, size.height - 20), inner);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
