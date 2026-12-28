import 'dart:math';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/kid_profile.dart';
import '../theme/app_theme.dart';

/// Tactile, bouncy 3D-lip button loved in kid-friendly learning apps.
class SprintButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color color;
  final Color shadowColor;
  final Color textColor;
  final double height;
  final bool fullWidth;

  const SprintButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = AppColors.primary,
    this.shadowColor = AppColors.primaryDark,
    this.textColor = Colors.white,
    this.height = 56,
    this.fullWidth = true,
  });

  @override
  State<SprintButton> createState() => _SprintButtonState();
}

class _SprintButtonState extends State<SprintButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final bgColor = enabled ? widget.color : AppColors.border;
    final lipColor = enabled ? widget.shadowColor : const Color(0xFFCBD5E1);
    final fgColor = enabled ? widget.textColor : AppColors.textSecondary;

    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled
          ? (_) {
              setState(() => _pressed = false);
              HapticFeedback.lightImpact();
              widget.onPressed?.call();
            }
          : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        width: widget.fullWidth ? double.infinity : null,
        height: widget.height,
        transform: Matrix4.translationValues(0, _pressed ? 3 : 0, 0),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            if (!_pressed)
              BoxShadow(
                color: lipColor,
                offset: const Offset(0, 4.5),
                blurRadius: 0,
              ),
          ],
        ),
        child: Row(
          mainAxisSize: widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.icon != null) ...[
              Icon(widget.icon, color: fgColor, size: 22),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                widget.label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: fgColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Circular kid avatar badge with colored background and emoji.
class AvatarBadge extends StatelessWidget {
  final KidAvatar avatar;
  final double size;
  final bool selected;

  const AvatarBadge({
    super.key,
    required this.avatar,
    this.size = 48,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: avatar.color.withValues(alpha: 0.18),
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AppColors.primary : avatar.color,
          width: selected ? 3.5 : 2,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        avatar.emoji,
        style: TextStyle(fontSize: size * 0.52),
      ),
    );
  }
}

/// Elevate-style animated MindSprint Score Ring (100..1000).
class SprintScoreRing extends StatelessWidget {
  final int score;
  final double size;
  final String subtitle;

  const SprintScoreRing({
    super.key,
    required this.score,
    this.size = 156,
    this.subtitle = 'MindSprint Score',
  });

  @override
  Widget build(BuildContext context) {
    final progress = (score / 1000.0).clamp(0.05, 1.0);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(size, size),
                painter: _RingPainter(progress: value),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$score',
                    style: TextStyle(
                      fontSize: size * 0.24,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                      letterSpacing: -1,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: size * 0.08,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  const _RingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.095;
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: (size.width - stroke) / 2,
    );

    final trackPaint = Paint()
      ..color = AppColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0, pi * 2, false, trackPaint);

    final sweepPaint = Paint()
      ..shader = const SweepGradient(
        startAngle: -pi / 2,
        endAngle: pi * 1.5,
        colors: [
          AppColors.primary,
          AppColors.readingPrimary,
          AppColors.logicPrimary,
          AppColors.gold,
          AppColors.primary,
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -pi / 2, pi * 2 * progress, false, sweepPaint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Lightweight celebratory confetti animation for game completion!
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key});

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    final rng = Random(42);
    const colors = [
      AppColors.gold,
      AppColors.mathPrimary,
      AppColors.readingPrimary,
      AppColors.memoryPrimary,
      AppColors.logicPrimary,
      AppColors.primary,
    ];
    _particles = List.generate(38, (i) {
      return _Particle(
        xStart: rng.nextDouble(),
        yOffset: rng.nextDouble() * 0.3,
        speed: 0.55 + rng.nextDouble() * 0.65,
        drift: (rng.nextDouble() - 0.5) * 0.16,
        size: 6 + rng.nextDouble() * 7,
        rotationSpeed: (rng.nextDouble() - 0.5) * 8,
        color: colors[i % colors.length],
      );
    });
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _ConfettiPainter(
              particles: _particles,
              t: _controller.value,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _Particle {
  final double xStart;
  final double yOffset;
  final double speed;
  final double drift;
  final double size;
  final double rotationSpeed;
  final Color color;

  const _Particle({
    required this.xStart,
    required this.yOffset,
    required this.speed,
    required this.drift,
    required this.size,
    required this.rotationSpeed,
    required this.color,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_Particle> particles;
  final double t;

  const _ConfettiPainter({required this.particles, required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final fade = (1.0 - max(0.0, (t - 0.65) / 0.35)).clamp(0.0, 1.0);
    for (final p in particles) {
      final y = (p.yOffset + t * p.speed) * size.height;
      final x = (p.xStart + sin(t * pi * 2) * p.drift) * size.width;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * p.rotationSpeed);
      final paint = Paint()..color = p.color.withValues(alpha: fade);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.6),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.t != t;
}

class StatPill extends StatelessWidget {
  final String emoji;
  final String text;
  final Color backgroundColor;
  final Color textColor;

  const StatPill({
    super.key,
    required this.emoji,
    required this.text,
    required this.backgroundColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
