import 'dart:math';
import 'package:flutter/material.dart';
import 'package:skysense_ai/theme/colors/app_colors.dart';

// ── Cloud Lightning Crack (Internal Cracks) ───────────────────────────────
class LightningCrackPainter extends CustomPainter {
  const LightningCrackPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final glow = Paint()
      ..color = AppColors.c_ff00e5ff.withValues(alpha: 0.8) // Cyan glow
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.miter
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final core = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.miter;

    final path = Path();
    
    // Main central crack
    path.moveTo(w * 0.5, h * 0.15);
    path.lineTo(w * 0.42, h * 0.35);
    path.lineTo(w * 0.60, h * 0.45);
    path.lineTo(w * 0.45, h * 0.70);
    path.lineTo(w * 0.55, h * 0.85);

    // Left branch
    path.moveTo(w * 0.42, h * 0.35);
    path.lineTo(w * 0.25, h * 0.40);
    path.lineTo(w * 0.15, h * 0.60);

    // Right branch
    path.moveTo(w * 0.60, h * 0.45);
    path.lineTo(w * 0.75, h * 0.50);
    path.lineTo(w * 0.85, h * 0.75);

    canvas.drawPath(path, glow);
    canvas.drawPath(path, core);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── Big Lightning Bolt ─────────────────────────────────────────────────────
class LightningBoltPainter extends CustomPainter {
  const LightningBoltPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final boltPaint = Paint()
      ..shader = LinearGradient(
        colors: [AppColors.c_ff00e5ff, AppColors.c_ff0077ff], // Changed to cyan/blue to match crack
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    // Glow
    canvas.drawPath(
      _getBoltPath(w, h),
      Paint()
        ..color = AppColors.c_ff00e5ff.withValues(alpha: 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15),
    );

    // Inner bright
    canvas.drawPath(_getBoltPath(w, h), boltPaint);
    
    // Core white line
    canvas.drawPath(
      _getBoltPath(w, h),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  Path _getBoltPath(double w, double h) {
    final bolt = Path();
    bolt.moveTo(w * 0.75, h * 0.05);
    bolt.lineTo(w * 0.25, h * 0.55);
    bolt.lineTo(w * 0.55, h * 0.55);
    bolt.lineTo(w * 0.25, h * 0.95);
    bolt.lineTo(w * 0.95, h * 0.40);
    bolt.lineTo(w * 0.55, h * 0.40);
    bolt.close();
    return bolt;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── Rain Cloud (Spring) ────────────────────────────────────────────────────
class RainCloudPainter extends CustomPainter {
  final bool showRain;
  const RainCloudPainter({this.showRain = true});
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Cloud body — bright blue gradient
    final cloudPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.c_ff6dd5fa, AppColors.c_ff2196f3],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final cloud = Path();
    cloud.addOval(Rect.fromCenter(center: Offset(w * 0.55, h * 0.32), width: w * 0.58, height: h * 0.48));
    cloud.addOval(Rect.fromCenter(center: Offset(w * 0.3, h * 0.38), width: w * 0.44, height: h * 0.40));
    cloud.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTRB(w * 0.08, h * 0.42, w * 0.88, h * 0.58),
      const Radius.circular(20),
    ));
    canvas.drawPath(cloud, cloudPaint);

    // Cloud highlight
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.32, h * 0.22), width: w * 0.16, height: h * 0.12),
      Paint()..color = Colors.white.withValues(alpha: 0.6),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.24, h * 0.34), width: w * 0.08, height: h * 0.08),
      Paint()..color = Colors.white.withValues(alpha: 0.4),
    );

    if (showRain) {
      // Rain drops (bright, glowing)
      final dropPaint = Paint()
        ..color = AppColors.c_ff90caf9
        ..style = PaintingStyle.fill;
      final dropGlow = Paint()
        ..color = AppColors.c_ff42a5f5.withValues(alpha: 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      _drop(canvas, Offset(w * 0.25, h * 0.74), w * 0.055, dropPaint, dropGlow);
      _drop(canvas, Offset(w * 0.50, h * 0.80), w * 0.055, dropPaint, dropGlow);
      _drop(canvas, Offset(w * 0.75, h * 0.74), w * 0.055, dropPaint, dropGlow);
    }
  }

  void _drop(Canvas canvas, Offset c, double r, Paint fill, Paint glow) {
    final rr = RRect.fromRectAndRadius(
      Rect.fromCenter(center: c, width: r * 1.6, height: r * 4),
      Radius.circular(r),
    );
    canvas.drawRRect(rr, glow);
    canvas.drawRRect(rr, fill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── Sun (Summer) ───────────────────────────────────────────────────────────
class SunPainter extends CustomPainter {
  const SunPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.25;

    // Outer glow
    canvas.drawCircle(
      Offset(cx, cy), r + 6,
      Paint()
        ..color = AppColors.c_ffffd54f.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // Rays (rounded capsules around the center)
    final rayPaint = Paint()
      ..shader = LinearGradient(
        colors: [AppColors.c_ffffd54f, AppColors.c_ffff8f00],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: size.width * 0.48));

    for (int i = 0; i < 8; i++) {
      final angle = (i * pi / 4) - pi / 2;
      final inner = r + size.width * 0.04;
      final outer = r + size.width * 0.18;
      final mx = cx + cos(angle) * ((inner + outer) / 2);
      final my = cy + sin(angle) * ((inner + outer) / 2);
      canvas.save();
      canvas.translate(mx, my);
      canvas.rotate(angle + pi / 2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: size.width * 0.09, height: outer - inner),
          Radius.circular(size.width * 0.045),
        ),
        rayPaint,
      );
      canvas.restore();
    }

    // Sun body
    canvas.drawCircle(
      Offset(cx, cy), r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.4),
          radius: 1.0,
          colors: [AppColors.c_ffffe082, AppColors.c_ffffb300],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)),
    );

    // Highlight
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - r * 0.2, cy - r * 0.25), width: r * 0.5, height: r * 0.3),
      Paint()..color = Colors.white.withValues(alpha: 0.55),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── Snowflake (Winter) ─────────────────────────────────────────────────────
class SnowflakePainter extends CustomPainter {
  const SnowflakePainter();
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.38;
    final strokeW = size.width * 0.09;

    // Outer glow
    canvas.drawCircle(
      Offset(cx, cy), r * 0.6,
      Paint()
        ..color = AppColors.c_ffb3e5fc.withValues(alpha: 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    final paint = Paint()
      ..color = AppColors.c_ff81d4fa
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // 6 main arms
    for (int i = 0; i < 6; i++) {
      final a = i * pi / 3;
      canvas.drawLine(Offset(cx, cy), Offset(cx + cos(a) * r, cy + sin(a) * r), paint);

      // Branches at 55% along each arm
      final bx = cx + cos(a) * r * 0.55;
      final by = cy + sin(a) * r * 0.55;
      canvas.drawLine(
        Offset(bx, by),
        Offset(bx + cos(a + pi / 4) * r * 0.25, by + sin(a + pi / 4) * r * 0.25),
        paint,
      );
      canvas.drawLine(
        Offset(bx, by),
        Offset(bx + cos(a - pi / 4) * r * 0.25, by + sin(a - pi / 4) * r * 0.25),
        paint,
      );
    }

    // Center crystal
    canvas.drawCircle(Offset(cx, cy), strokeW * 0.7, Paint()..color = AppColors.c_ff81d4fa);
    canvas.drawCircle(Offset(cx, cy), strokeW * 0.35, Paint()..color = Colors.white.withValues(alpha: 0.6));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── Autumn Leaf ────────────────────────────────────────────────────────────
class AutumnLeafPainter extends CustomPainter {
  const AutumnLeafPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final cy = h * 0.45;

    // Outer glow
    canvas.drawCircle(
      Offset(cx, cy), w * 0.22,
      Paint()
        ..color = AppColors.c_ffff9800.withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // Leaf body gradient
    final leafPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.3),
        radius: 1.0,
        colors: [AppColors.c_ffffcc02, AppColors.c_ffff6d00],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    // Build maple leaf with 5 lobes
    final path = Path();
    _lobe(path, cx, cy, w * 0.28, -pi / 2);           // Top
    _lobe(path, cx, cy, w * 0.24, -pi / 2 - pi / 4);  // Top-left
    _lobe(path, cx, cy, w * 0.24, -pi / 2 + pi / 4);  // Top-right
    _lobe(path, cx, cy, w * 0.20, -pi);                // Left
    _lobe(path, cx, cy, w * 0.20, 0);                  // Right
    canvas.drawPath(path, leafPaint);

    // Stem
    canvas.drawLine(
      Offset(cx, cy + h * 0.02),
      Offset(cx, h * 0.88),
      Paint()
        ..color = AppColors.c_ffbf360c
        ..strokeWidth = w * 0.05
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );

    // Center vein
    final veinP = Paint()
      ..color = AppColors.c_ffe65100.withValues(alpha: 0.45)
      ..strokeWidth = w * 0.02
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(cx, cy - h * 0.18), Offset(cx, cy + h * 0.04), veinP);
    canvas.drawLine(Offset(cx, cy - h * 0.06), Offset(cx - w * 0.16, cy - h * 0.14), veinP);
    canvas.drawLine(Offset(cx, cy - h * 0.06), Offset(cx + w * 0.16, cy - h * 0.14), veinP);

    // Highlight spot
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - w * 0.06, cy - h * 0.12), width: w * 0.12, height: h * 0.08),
      Paint()..color = Colors.white.withValues(alpha: 0.35),
    );
  }

  void _lobe(Path path, double cx, double cy, double radius, double angle) {
    final mx = cx + cos(angle) * radius * 0.5;
    final my = cy + sin(angle) * radius * 0.5;
    final ex = cx + cos(angle) * radius;
    final ey = cy + sin(angle) * radius;
    path.moveTo(cx, cy);
    path.quadraticBezierTo(
      mx + cos(angle + pi / 2) * radius * 0.4,
      my + sin(angle + pi / 2) * radius * 0.4,
      ex, ey,
    );
    path.quadraticBezierTo(
      mx - cos(angle + pi / 2) * radius * 0.4,
      my - sin(angle + pi / 2) * radius * 0.4,
      cx, cy,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
