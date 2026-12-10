import 'dart:math' as math;

import 'package:flutter/material.dart';

class ReelPilotLogo extends StatelessWidget {
  final double size;
  final bool showGlow;

  const ReelPilotLogo({super.key, this.size = 58, this.showGlow = true});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _ReelPilotMarkPainter(showGlow: showGlow)),
    );
  }
}

class _ReelPilotMarkPainter extends CustomPainter {
  final bool showGlow;

  const _ReelPilotMarkPainter({required this.showGlow});

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final center = Offset(width / 2, height / 2);
    final bounds = Rect.fromLTWH(0, 0, width, height);

    final background = RRect.fromRectAndRadius(
      bounds,
      Radius.circular(width * 0.28),
    );

    if (showGlow) {
      canvas.drawRRect(
        background,
        Paint()
          ..color = const Color(0x557957FF)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, width * 0.17),
      );
    }

    canvas.drawRRect(
      background,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFB36BFF), Color(0xFF7855FF), Color(0xFF281755)],
          stops: [0.0, 0.52, 1.0],
        ).createShader(bounds),
    );

    canvas.drawRRect(
      background.deflate(width * 0.02),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width * 0.022
        ..color = const Color(0x55FFFFFF),
    );

    final orbitBounds = Rect.fromCenter(
      center: center,
      width: width * 0.60,
      height: height * 0.60,
    );

    final orbitPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width * 0.064
      ..shader = const SweepGradient(
        startAngle: 0,
        endAngle: math.pi * 2,
        colors: [Color(0xFFFFFFFF), Color(0xFF49E6D0), Color(0xFFFFFFFF)],
      ).createShader(orbitBounds);

    canvas.drawArc(
      orbitBounds,
      math.pi * 0.16,
      math.pi * 1.42,
      false,
      orbitPaint,
    );

    final playPath = Path()
      ..moveTo(width * 0.405, height * 0.33)
      ..lineTo(width * 0.405, height * 0.67)
      ..lineTo(width * 0.69, height * 0.50)
      ..close();

    canvas.drawPath(playPath, Paint()..color = Colors.white);

    final sparkCenter = Offset(width * 0.742, height * 0.247);

    if (showGlow) {
      canvas.drawCircle(
        sparkCenter,
        width * 0.075,
        Paint()
          ..color = const Color(0x9949E6D0)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, width * 0.08),
      );
    }

    canvas.drawCircle(
      sparkCenter,
      width * 0.043,
      Paint()..color = const Color(0xFF49E6D0),
    );
  }

  @override
  bool shouldRepaint(covariant _ReelPilotMarkPainter oldDelegate) {
    return oldDelegate.showGlow != showGlow;
  }
}
