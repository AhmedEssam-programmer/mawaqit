import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/app_theme.dart';
import 'home_page.dart';

/// شاشة بداية متحركة: الحلقتان تترسمان، النجمة والهلال يظهروا، ثم اسم التطبيق بالخط الأميري
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2800))
      ..forward().whenComplete(() => Future.delayed(const Duration(milliseconds: 350), _next));
  }

  void _next() {
    if (_left || !mounted) return;
    _left = true;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (_, __, ___) => const HomePage(),
      transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
    ));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// تقدّم مرحلة بين [a] و [b] من زمن الحركة الكلي (0..1)
  double _t(double a, double b, [Curve curve = Curves.easeOut]) =>
      curve.transform(((_c.value - a) / (b - a)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.green,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _next, // لمسة = تخطّي
        child: Center(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final title = _t(.64, .89);
              final english = _t(.72, .95);
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomPaint(
                    size: const Size(200, 200),
                    painter: _LogoPainter(
                      rings: _t(0, .43),
                      star: _t(.21, .61, Curves.easeOutCubic),
                      moon: _t(.46, .71),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Opacity(
                    opacity: title,
                    child: Transform.translate(
                      offset: Offset(0, 14 * (1 - title)),
                      child: Text('مواقيت الصلاة',
                          style: AppTheme.title(36, color: AppColors.ivory)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Opacity(
                    opacity: english,
                    child: Text(
                      'Mawaqit',
                      style: GoogleFonts.cinzel(
                        fontSize: 18,
                        letterSpacing: 6,
                        fontWeight: FontWeight.w500,
                        color: AppColors.goldSoft,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(height: 2, width: 56 * _t(.82, 1.0), color: AppColors.gold),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  final double rings, star, moon; // كل واحد من 0 لـ 1
  const _LogoPainter({required this.rings, required this.star, required this.moon});

  static const _gold = Color(0xFFD4AF37);
  static const _gold2 = Color(0xFFECCD6E);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final c = size.center(Offset.zero);

    // الحلقتان الذهبيتان (بترتسم من الأعلى في اتجاه عقارب الساعة)
    final p1 = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.0127
      ..strokeCap = StrokeCap.round
      ..color = _gold;
    final p2 = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.0045
      ..color = _gold;
    canvas.drawArc(Rect.fromCircle(center: c, radius: s * 0.43), -math.pi / 2,
        2 * math.pi * rings, false, p1);
    canvas.drawArc(Rect.fromCircle(center: c, radius: s * 0.40), -math.pi / 2,
        2 * math.pi * rings, false, p2);

    // النجمة الثمانية = مربعان متداخلان (الثاني مدوّر 45°) كمسار واحد عشان الشفافية تتوزع صح
    if (star > 0) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(-math.pi / 4 * (1 - star));
      canvas.scale(0.6 + 0.4 * star);
      final half = s * 0.254;
      final sq = Path()..addRect(Rect.fromCenter(center: Offset.zero, width: 2 * half, height: 2 * half));
      final sq45 = sq.transform(Matrix4.rotationZ(math.pi / 4).storage);
      final starPath = Path.combine(PathOperation.union, sq, sq45);
      canvas.drawPath(starPath, Paint()..color = _gold.withAlpha((255 * star).round()));
      canvas.restore();
    }

    // القرص الأخضر والهلال
    if (moon > 0) {
      final a = (255 * moon).round();
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.scale(0.8 + 0.2 * moon);
      canvas.drawCircle(Offset.zero, s * 0.161, Paint()..color = AppColors.green.withAlpha(a));
      canvas.drawCircle(
        Offset.zero,
        s * 0.161,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.004
          ..color = _gold2.withAlpha(a),
      );
      final r = s * 0.105;
      final crescent = Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: Offset(-s * 0.01, 0), radius: r)),
        Path()..addOval(Rect.fromCircle(center: Offset(s * 0.035, -s * 0.02), radius: r)),
      );
      canvas.drawPath(crescent, Paint()..color = _gold.withAlpha(a));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _LogoPainter old) =>
      old.rings != rings || old.star != star || old.moon != moon;
}
