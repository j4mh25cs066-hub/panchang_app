import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/sanatan_theme.dart';

/// Renders the lunar disc for a given [illumination] (0..1) and [isWaxing].
class MoonPhaseIcon extends StatelessWidget {
  const MoonPhaseIcon({
    super.key,
    required this.illumination,
    required this.isWaxing,
    this.size = 52,
  });

  final double illumination;
  final bool isWaxing;
  final double size;

  @override
  Widget build(BuildContext context) {
    final pct = (illumination.clamp(0.0, 1.0) * 100).round();
    return Semantics(
      label: '${isWaxing ? 'Waxing' : 'Waning'} moon, $pct% illuminated',
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _MoonPhasePainter(
            illumination: illumination.clamp(0.0, 1.0),
            isWaxing: isWaxing,
          ),
        ),
      ),
    );
  }
}

class _MoonPhasePainter extends CustomPainter {
  _MoonPhasePainter({
    required this.illumination,
    required this.isWaxing,
  });

  final double illumination;
  final bool isWaxing;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 1.5;
    final circleRect = Rect.fromCircle(center: center, radius: radius);

    // Base dark side of the Moon
    final darkPaint = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, darkPaint);

    // Illuminated lunar surface
    final litPaint = Paint()
      ..color = const Color(0xFFF3EFE4)
      ..style = PaintingStyle.fill;

    if (illumination > 0.02) {
      if (illumination >= 0.98) {
        canvas.drawCircle(center, radius, litPaint);
      } else {
        // Terminator ellipse horizontal semi-axis scales with cos(phaseAngle) = 2*illum - 1
        final k = (2.0 * illumination) - 1.0; // -1 (new) -> 0 (quarter) -> +1 (full)
        final rx = (radius * k.abs()).clamp(0.5, radius);

        final path = Path();
        if (isWaxing) {
          // Right semicircle lit
          path.addArc(circleRect, -math.pi / 2, math.pi);
          final terminatorRect = Rect.fromCenter(
            center: center,
            width: rx * 2,
            height: radius * 2,
          );
          // For crescent (k < 0), subtract inner half; for gibbous (k > 0), add inner half.
          path.arcTo(
            terminatorRect,
            math.pi / 2,
            k >= 0 ? math.pi : -math.pi,
            false,
          );
        } else {
          // Left semicircle lit
          path.addArc(circleRect, math.pi / 2, math.pi);
          final terminatorRect = Rect.fromCenter(
            center: center,
            width: rx * 2,
            height: radius * 2,
          );
          path.arcTo(
            terminatorRect,
            -math.pi / 2,
            k >= 0 ? math.pi : -math.pi,
            false,
          );
        }
        path.close();
        canvas.drawPath(path, litPaint);
      }
    }

    // Subtle sky-blue/sand border for crisp definition on white cards
    final borderPaint = Paint()
      ..color = AppColors.skyBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, radius, borderPaint);
  }

  @override
  bool shouldRepaint(_MoonPhasePainter oldDelegate) {
    return oldDelegate.illumination != illumination ||
        oldDelegate.isWaxing != isWaxing;
  }
}
