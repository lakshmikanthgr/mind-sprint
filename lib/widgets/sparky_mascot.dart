import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

enum SparkyMood {
  happy,
  excited,
  thinking,
  proud,
}

class SparkyMascot extends StatefulWidget {
  final double size;
  final SparkyMood mood;
  final bool animate;

  const SparkyMascot({
    super.key,
    this.size = 84,
    this.mood = SparkyMood.happy,
    this.animate = true,
  });

  @override
  State<SparkyMascot> createState() => _SparkyMascotState();
}

class _SparkyMascotState extends State<SparkyMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    if (widget.animate) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final bob = widget.animate
            ? sin(_controller.value * pi * 2) * (widget.size * 0.04)
            : 0.0;
        return Transform.translate(
          offset: Offset(0, bob),
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: CustomPaint(
              painter: _SparkyPainter(mood: widget.mood),
            ),
          ),
        );
      },
    );
  }
}

class _SparkyPainter extends CustomPainter {
  final SparkyMood mood;

  const _SparkyPainter({required this.mood});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h * 0.56;
    final r = w * 0.38;

    // Soft ambient halo
    final haloPaint = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx, cy), r * 1.18, haloPaint);

    // Little lightning/spark tuft on head
    final tuftPath = Path()
      ..moveTo(cx - r * 0.14, cy - r * 0.85)
      ..lineTo(cx + r * 0.06, cy - r * 1.38)
      ..lineTo(cx + r * 0.08, cy - r * 1.02)
      ..lineTo(cx + r * 0.28, cy - r * 1.16)
      ..lineTo(cx + r * 0.12, cy - r * 0.8)
      ..close();
    canvas.drawPath(
      tuftPath,
      Paint()..color = AppColors.gold,
    );

    // Cute rounded ear buds / headphones feel
    final earPaint = Paint()..color = AppColors.primaryDark;
    canvas.drawCircle(Offset(cx - r * 0.92, cy - r * 0.05), r * 0.24, earPaint);
    canvas.drawCircle(Offset(cx + r * 0.92, cy - r * 0.05), r * 0.24, earPaint);

    // Main vibrant rounded body
    final bodyRect = Rect.fromCircle(center: Offset(cx, cy), radius: r);
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(bodyRect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: r * 1.95, height: r * 1.85),
        Radius.circular(r * 0.72),
      ),
      bodyPaint,
    );

    // Inner bright face visor
    final facePaint = Paint()..color = const Color(0xFFFFFBF0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, cy + r * 0.05),
          width: r * 1.48,
          height: r * 1.18,
        ),
        Radius.circular(r * 0.48),
      ),
      facePaint,
    );

    // Rosy cheeks
    final cheekPaint = Paint()
      ..color = const Color(0xFFFF8FA3).withValues(alpha: 0.55);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - r * 0.44, cy + r * 0.22),
        width: r * 0.24,
        height: r * 0.14,
      ),
      cheekPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx + r * 0.44, cy + r * 0.22),
        width: r * 0.24,
        height: r * 0.14,
      ),
      cheekPaint,
    );

    // Eyes
    final eyePaint = Paint()
      ..color = AppColors.textPrimary
      ..style = PaintingStyle.fill;
    final eyeStroke = Paint()
      ..color = AppColors.textPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(2.2, w * 0.032)
      ..strokeCap = StrokeCap.round;

    final leftEye = Offset(cx - r * 0.32, cy - r * 0.04);
    final rightEye = Offset(cx + r * 0.32, cy - r * 0.04);

    if (mood == SparkyMood.excited || mood == SparkyMood.proud) {
      // Joyful curved ^ ^ eyes
      final leftArc = Rect.fromCircle(center: leftEye.translate(0, r * 0.06), radius: r * 0.14);
      final rightArc = Rect.fromCircle(center: rightEye.translate(0, r * 0.06), radius: r * 0.14);
      canvas.drawArc(leftArc, pi * 1.1, pi * 0.8, false, eyeStroke);
      canvas.drawArc(rightArc, pi * 1.1, pi * 0.8, false, eyeStroke);
    } else {
      final eyeRadius = r * 0.125;
      canvas.drawCircle(leftEye, eyeRadius, eyePaint);
      canvas.drawCircle(rightEye, eyeRadius, eyePaint);
      // Sparkle highlights
      final shine = Paint()..color = Colors.white;
      canvas.drawCircle(
        leftEye.translate(-eyeRadius * 0.28, -eyeRadius * 0.3),
        eyeRadius * 0.38,
        shine,
      );
      canvas.drawCircle(
        rightEye.translate(-eyeRadius * 0.28, -eyeRadius * 0.3),
        eyeRadius * 0.38,
        shine,
      );
    }

    // Mouth
    final mouthPaint = Paint()
      ..color = AppColors.textPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(2.2, w * 0.03)
      ..strokeCap = StrokeCap.round;

    if (mood == SparkyMood.thinking) {
      canvas.drawLine(
        Offset(cx - r * 0.14, cy + r * 0.25),
        Offset(cx + r * 0.16, cy + r * 0.22),
        mouthPaint,
      );
    } else if (mood == SparkyMood.excited) {
      final smilePath = Path()
        ..moveTo(cx - r * 0.22, cy + r * 0.18)
        ..quadraticBezierTo(cx, cy + r * 0.45, cx + r * 0.22, cy + r * 0.18)
        ..close();
      canvas.drawPath(smilePath, Paint()..color = const Color(0xFFFF6B6B));
      canvas.drawPath(smilePath, mouthPaint);
    } else {
      final smilePath = Path()
        ..moveTo(cx - r * 0.2, cy + r * 0.2)
        ..quadraticBezierTo(cx, cy + r * 0.38, cx + r * 0.2, cy + r * 0.2);
      canvas.drawPath(smilePath, mouthPaint);
    }

    // Proud golden crown/star badge
    if (mood == SparkyMood.proud) {
      final starPaint = Paint()..color = AppColors.gold;
      canvas.drawCircle(Offset(cx + r * 0.72, cy - r * 0.72), r * 0.2, starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparkyPainter oldDelegate) =>
      oldDelegate.mood != mood;
}
