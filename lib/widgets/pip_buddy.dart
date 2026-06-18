import 'package:flutter/material.dart';

import 'peblo_tokens.dart';

enum PipMood { idle, listening, happy, sad }

class PipBuddy extends StatelessWidget {
  final PipMood mood;
  final double size;

  const PipBuddy({super.key, required this.mood, this.size = 140});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: PebloTokens.motionQuick,
      child: SizedBox(
        key: ValueKey(mood),
        width: size,
        height: size,
        child: CustomPaint(
          painter: _PipPainter(mood: mood),
        ),
      ),
    );
  }
}

class _PipPainter extends CustomPainter {
  final PipMood mood;
  _PipPainter({required this.mood});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bodyPaint = Paint()..color = Colors.white.withOpacity(0.92);
    final outlinePaint = Paint()
      ..color = PebloTokens.duskForestDeep.withOpacity(0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.02;

    // Body — rounded square "head/torso" combo, friendly and simple.
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.12, h * 0.18, w * 0.76, h * 0.7),
      Radius.circular(w * 0.22),
    );
    canvas.drawRRect(bodyRect, bodyPaint);
    canvas.drawRRect(bodyRect, outlinePaint);

    // Antenna + gear (Pip's signature — echoes the lost gear in the
    // story and the quiz's correct answer).
    final antennaPaint = Paint()
      ..color = PebloTokens.duskForestDeep.withOpacity(0.4)
      ..strokeWidth = w * 0.025
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(w * 0.5, h * 0.18),
      Offset(w * 0.5, h * 0.05),
      antennaPaint,
    );
    _drawGear(
        canvas, Offset(w * 0.5, h * 0.05), w * 0.07, PebloTokens.pipGearBlue);

    // Eyes — position/shape vary slightly by mood for personality.
    final eyePaint = Paint()..color = PebloTokens.duskForestDeep;
    final eyeY = mood == PipMood.sad ? h * 0.42 : h * 0.4;
    final eyeRadius = mood == PipMood.happy ? w * 0.05 : w * 0.045;
    canvas.drawCircle(Offset(w * 0.36, eyeY), eyeRadius, eyePaint);
    canvas.drawCircle(Offset(w * 0.64, eyeY), eyeRadius, eyePaint);

    if (mood == PipMood.listening) {
      // A small "sound wave" cue near the ear region to suggest Pip is
      // actively listening to the narration alongside the child.
      final wavePaint = Paint()
        ..color = PebloTokens.pipGearBlue
        ..strokeWidth = w * 0.018
        ..style = PaintingStyle.stroke;
      for (var i = 0; i < 3; i++) {
        final r = w * (0.08 + i * 0.035);
        canvas.drawArc(
          Rect.fromCircle(center: Offset(w * 0.5, h * 0.5), radius: r),
          -0.6,
          1.2,
          false,
          wavePaint,
        );
      }
    }

    // Mouth — distinct path per mood.
    final mouthPaint = Paint()
      ..color = PebloTokens.duskForestDeep
      ..strokeWidth = w * 0.035
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final mouthPath = Path();
    final mouthCenterY = h * 0.62;
    switch (mood) {
      case PipMood.happy:
        mouthPath.moveTo(w * 0.36, mouthCenterY);
        mouthPath.quadraticBezierTo(
          w * 0.5,
          mouthCenterY + h * 0.12,
          w * 0.64,
          mouthCenterY,
        );
        break;
      case PipMood.sad:
        mouthPath.moveTo(w * 0.38, mouthCenterY + h * 0.05);
        mouthPath.quadraticBezierTo(
          w * 0.5,
          mouthCenterY - h * 0.04,
          w * 0.62,
          mouthCenterY + h * 0.05,
        );
        break;
      case PipMood.listening:
      case PipMood.idle:
        mouthPath.moveTo(w * 0.4, mouthCenterY);
        mouthPath.lineTo(w * 0.6, mouthCenterY);
        break;
    }
    canvas.drawPath(mouthPath, mouthPaint);
  }

  void _drawGear(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()..color = color;
    const teeth = 8;
    final path = Path();
    for (var i = 0; i < teeth; i++) {
      final angle = (i / teeth) * 2 * 3.14159265;
      final outer = center + Offset.fromDirection(angle, radius);
      final inner = center +
          Offset.fromDirection(angle + (3.14159265 / teeth), radius * 0.6);
      if (i == 0) {
        path.moveTo(outer.dx, outer.dy);
      } else {
        path.lineTo(outer.dx, outer.dy);
      }
      path.lineTo(inner.dx, inner.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
    canvas.drawCircle(center, radius * 0.3,
        Paint()..color = PebloTokens.duskForestDeep.withOpacity(0.3));
  }

  @override
  bool shouldRepaint(covariant _PipPainter oldDelegate) =>
      oldDelegate.mood != mood;
}
