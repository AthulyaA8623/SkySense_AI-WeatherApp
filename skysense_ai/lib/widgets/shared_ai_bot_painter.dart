import 'dart:math';
import 'package:flutter/material.dart';
import 'package:skysense_ai/theme/colors/app_colors.dart';

/// Custom painter that draws the SkySense AI bot character.
/// Inspired by the cute floating chatbot with dark visor, cyan eyes,
/// headset mic, capsule body, small feet, and ground shadow.
class AiBotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Scale factor based on the desired size (base size is 100x100)
    final scale = size.width / 100;
    final cx = size.width / 2;
    final cy = size.height * 0.42; // Head center — bot is top-heavy

    // ── Helpers ──────────────────────────────────────────────────────────
    Paint bodyGrad(Rect r) => Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [AppColors.c_ffa8c4ff, AppColors.c_ff6b8eff, AppColors.c_ff4466dd],
      ).createShader(r);

    Paint darkVisor(Rect r) => Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.15),
        radius: 0.85,
        colors: const [AppColors.c_ff1a2b7b, AppColors.c_ff0a0e3a],
      ).createShader(r);

    final cyanSolid = Paint()..color = AppColors.c_ff00f0ff;
    Paint cyanGlow([double blur = 8]) => Paint()
      ..color = AppColors.c_ff00f0ff.withValues(alpha: 0.6)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);

    // ── Ground shadow ───────────────────────────────────────────────────
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, size.height * 0.92), width: 70 * scale, height: 16 * scale),
      Paint()
        ..color = AppColors.c_ff0a0e3a.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // ── Antenna stick ───────────────────────────────────────────────────
    final antStroke = Paint()
      ..color = AppColors.c_ff80ffe8
      ..strokeWidth = 2.5 * scale
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(cx + 18 * scale, cy - 42 * scale), Offset(cx + 26 * scale, cy - 60 * scale), antStroke);

    // Antenna tip glow
    canvas.drawCircle(Offset(cx + 26 * scale, cy - 61 * scale), 7 * scale, cyanGlow(6 * scale));
    canvas.drawCircle(Offset(cx + 26 * scale, cy - 61 * scale), 4 * scale, cyanSolid);

    // ── Ears / side nodes ───────────────────────────────────────────────
    final earW = 14.0 * scale, earH = 22.0 * scale;
    final earRectL = Rect.fromCenter(center: Offset(cx - 48 * scale, cy + 2 * scale), width: earW, height: earH);
    final earRectR = Rect.fromCenter(center: Offset(cx + 48 * scale, cy + 2 * scale), width: earW, height: earH);
    canvas.drawRRect(RRect.fromRectAndRadius(earRectL, Radius.circular(7 * scale)), bodyGrad(earRectL));
    canvas.drawRRect(RRect.fromRectAndRadius(earRectR, Radius.circular(7 * scale)), bodyGrad(earRectR));

    // ── Arms (floating, angled outward) ─────────────────────────────────
    void drawArm(double ox, double oy, double angle) {
      canvas.save();
      canvas.translate(cx + ox * scale, cy + oy * scale);
      canvas.rotate(angle);
      final r = Rect.fromCenter(center: Offset.zero, width: 18 * scale, height: 38 * scale);
      canvas.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(9 * scale)), bodyGrad(r));
      canvas.restore();
    }
    drawArm(-46, 50, pi / 5);
    drawArm(46, 50, -pi / 5);

    // ── Body (capsule) ──────────────────────────────────────────────────
    final bodyR = Rect.fromCenter(center: Offset(cx, cy + 52 * scale), width: 56 * scale, height: 64 * scale);
    canvas.drawRRect(RRect.fromRectAndRadius(bodyR, Radius.circular(28 * scale)), bodyGrad(bodyR));

    // Body highlight
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx - 8 * scale, cy + 40 * scale), width: 22 * scale, height: 30 * scale),
        Radius.circular(11 * scale),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.12),
    );

    // Cyan dot on belly
    canvas.drawCircle(Offset(cx, cy + 62 * scale), 5 * scale, cyanGlow(5 * scale));
    canvas.drawCircle(Offset(cx, cy + 62 * scale), 3 * scale, cyanSolid);

    // ── Feet (two small capsules) ───────────────────────────────────────
    final footPaint = bodyGrad(Rect.fromCenter(center: Offset(cx, cy + 82 * scale), width: 40 * scale, height: 20 * scale));
    final footL = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx - 12 * scale, cy + 84 * scale), width: 14 * scale, height: 18 * scale),
      Radius.circular(7 * scale),
    );
    final footR = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx + 12 * scale, cy + 84 * scale), width: 14 * scale, height: 18 * scale),
      Radius.circular(7 * scale),
    );
    canvas.drawRRect(footL, footPaint);
    canvas.drawRRect(footR, footPaint);

    // Foot glow
    canvas.drawCircle(Offset(cx - 12 * scale, cy + 90 * scale), 5 * scale, cyanGlow(4 * scale));
    canvas.drawCircle(Offset(cx + 12 * scale, cy + 90 * scale), 5 * scale, cyanGlow(4 * scale));

    // ── Head (large round helmet) ───────────────────────────────────────
    final headR = Rect.fromCenter(center: Offset(cx, cy), width: 96 * scale, height: 88 * scale);
    canvas.drawOval(headR, bodyGrad(headR));

    // Helmet shine (top-left glass reflection)
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - 14 * scale, cy - 18 * scale), width: 36 * scale, height: 20 * scale),
      Paint()..color = Colors.white.withValues(alpha: 0.18),
    );

    // ── Dark visor / face plate ─────────────────────────────────────────
    final visorR = Rect.fromCenter(center: Offset(cx, cy + 4 * scale), width: 80 * scale, height: 64 * scale);
    canvas.drawRRect(RRect.fromRectAndRadius(visorR, Radius.circular(32 * scale)), darkVisor(visorR));

    // ── Eyes (glowing cyan) ─────────────────────────────────────────────
    _drawEye(canvas, Offset(cx - 16 * scale, cy - 2 * scale), 9 * scale, 12 * scale, scale);
    _drawEye(canvas, Offset(cx + 16 * scale, cy - 2 * scale), 9 * scale, 12 * scale, scale);

    // ── Smile ───────────────────────────────────────────────────────────
    final smile = Path()
      ..moveTo(cx - 14 * scale, cy + 16 * scale)
      ..quadraticBezierTo(cx, cy + 28 * scale, cx + 14 * scale, cy + 16 * scale)
      ..quadraticBezierTo(cx, cy + 22 * scale, cx - 14 * scale, cy + 16 * scale);
    canvas.drawPath(smile, Paint()..color = Colors.white);

    // ── Headset mic wire ────────────────────────────────────────────────
    final wirePaint = Paint()
      ..color = AppColors.c_ff00f0ff
      ..strokeWidth = 2.5 * scale
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final wire = Path()
      ..moveTo(cx + 40 * scale, cy + 10 * scale)
      ..quadraticBezierTo(cx + 36 * scale, cy + 28 * scale, cx + 18 * scale, cy + 26 * scale);
    canvas.drawPath(wire, wirePaint);

    // Mic capsule
    final micR = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx + 15 * scale, cy + 26 * scale), width: 14 * scale, height: 7 * scale),
      Radius.circular(3.5 * scale),
    );
    canvas.drawRRect(micR, cyanSolid);
    canvas.drawRRect(micR, cyanGlow(4 * scale));
  }

  // ── Eye helper ──────────────────────────────────────────────────────────
  void _drawEye(Canvas canvas, Offset c, double rw, double rh, double scale) {
    // Outer glow
    canvas.drawOval(
      Rect.fromCenter(center: c, width: (rw * 2 + 6) * scale, height: (rh * 2 + 6) * scale),
      Paint()
        ..color = AppColors.c_ff00f0ff.withValues(alpha: 0.45)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6 * scale),
    );
    // Eye fill
    canvas.drawOval(
      Rect.fromCenter(center: c, width: rw * 2 * scale, height: rh * 2 * scale),
      Paint()..color = AppColors.c_ff00f0ff,
    );
    // Inner bright spot
    canvas.drawOval(
      Rect.fromCenter(center: Offset(c.dx - 2 * scale, c.dy - 3 * scale), width: 5 * scale, height: 6 * scale),
      Paint()..color = Colors.white.withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
