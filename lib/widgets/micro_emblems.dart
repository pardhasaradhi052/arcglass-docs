import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/liquid_glass_theme.dart';

/// Glowing icy light-blue Iron Man Arc Reactor medallion with pulsing
/// concentric frosted cyan energy rings, matching the reference screenshots.
class ArcReactorEmblem extends StatefulWidget {
  const ArcReactorEmblem({
    super.key,
    this.size = 42,
    this.animate = true,
    this.compact = false,
  });

  final double size;
  final bool animate;
  final bool compact;

  @override
  State<ArcReactorEmblem> createState() => _ArcReactorEmblemState();
}

class _ArcReactorEmblemState extends State<ArcReactorEmblem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    if (widget.animate) _pulse.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant ArcReactorEmblem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!widget.animate && _pulse.isAnimating) {
      _pulse.stop();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, _) {
          final p = widget.animate ? Curves.easeInOut.transform(_pulse.value) : 0.4;
          return CustomPaint(
            painter: _ArcReactorPainter(pulse: p, compact: widget.compact),
          );
        },
      ),
    );
  }
}

class _ArcReactorPainter extends CustomPainter {
  _ArcReactorPainter({required this.pulse, required this.compact});
  final double pulse;
  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide / 2;

    if (!compact) {
      // Soft icy outer glow halo
      canvas.drawCircle(
        c,
        r * (0.98 + pulse * 0.08),
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFF7CD8F7).withValues(alpha: 0.45 + pulse * 0.2),
              const Color(0xFFBFE9FA).withValues(alpha: 0.22),
              Colors.transparent,
            ],
            stops: const [0.45, 0.78, 1.0],
          ).createShader(Rect.fromCircle(center: c, radius: r * 1.05)),
      );
    }

    // Outer metallic-cyan ring
    canvas.drawCircle(
      c,
      r * 0.72,
      Paint()..color = const Color(0xFFEAF7FD),
    );
    canvas.drawCircle(
      c,
      r * 0.72,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.09
        ..color = const Color(0xFF39A9DC),
    );

    // 10 radial coils
    final coilPaint = Paint()
      ..strokeWidth = r * 0.085
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF1B7AA8);
    for (int i = 0; i < 10; i++) {
      final a = (i / 10) * math.pi * 2 - math.pi / 2;
      final p1 = c + Offset(math.cos(a), math.sin(a)) * (r * 0.44);
      final p2 = c + Offset(math.cos(a), math.sin(a)) * (r * 0.65);
      canvas.drawLine(p1, p2, coilPaint);
    }

    // Inner bright cyan core
    canvas.drawCircle(
      c,
      r * (0.34 + pulse * 0.03),
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white,
            const Color(0xFF8BE2FF),
            const Color(0xFF2FA4DB),
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(Rect.fromCircle(center: c, radius: r * 0.37)),
    );
  }

  @override
  bool shouldRepaint(covariant _ArcReactorPainter oldDelegate) =>
      oldDelegate.pulse != pulse;
}

/// Circular elevated pop-culture micro-badge pinned at the top-right corner of
/// each editor tile (matching the reference screenshot).
class CircularMicroBadge extends StatelessWidget {
  const CircularMicroBadge({
    super.key,
    required this.backgroundColor,
    required this.child,
    this.size = 24,
    this.borderColor,
  });

  final Color backgroundColor;
  final Widget child;
  final double size;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor,
        border: Border.all(
          color: borderColor ?? Colors.white.withValues(alpha: 0.92),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}

/// Spider-Man crimson web circular badge.
class SpiderWebEmblem extends StatelessWidget {
  const SpiderWebEmblem({super.key, this.size = 22});
  final double size;

  @override
  Widget build(BuildContext context) {
    return CircularMicroBadge(
      size: size,
      backgroundColor: LiquidGlassTheme.spideyCrimson,
      child: CustomPaint(
        size: Size.square(size * 0.68),
        painter: _SpiderBadgePainter(),
      ),
    );
  }
}

class _SpiderBadgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide / 2;
    final web = Paint()
      ..color = Colors.black.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    canvas.drawCircle(c, r * 0.52, web);
    canvas.drawCircle(c, r * 0.88, web);
    final spider = Paint()..color = const Color(0xFF14161A);
    canvas.drawOval(
      Rect.fromCenter(center: c, width: r * 0.42, height: r * 0.56),
      spider,
    );
    final legs = Paint()
      ..color = const Color(0xFF14161A)
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round;
    for (final s in [-1.0, 1.0]) {
      canvas.drawLine(c + Offset(s * r * 0.16, -r * 0.16),
          c + Offset(s * r * 0.68, -r * 0.52), legs);
      canvas.drawLine(c + Offset(s * r * 0.2, 0),
          c + Offset(s * r * 0.78, -r * 0.04), legs);
      canvas.drawLine(c + Offset(s * r * 0.18, r * 0.16),
          c + Offset(s * r * 0.68, r * 0.52), legs);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Loki horned-helm royal emerald & antique gold circular badge.
class LokiHelmEmblem extends StatelessWidget {
  const LokiHelmEmblem({super.key, this.size = 22});
  final double size;

  @override
  Widget build(BuildContext context) {
    return CircularMicroBadge(
      size: size,
      backgroundColor: LiquidGlassTheme.lokiEmerald,
      child: CustomPaint(
        size: Size.square(size * 0.74),
        painter: _LokiHelmPainter(),
      ),
    );
  }
}

class _LokiHelmPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final gold = Paint()
      ..color = const Color(0xFFFFD859)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.15
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final leftHorn = Path()
      ..moveTo(w * 0.30, h * 0.74)
      ..quadraticBezierTo(w * 0.12, h * 0.46, w * 0.18, h * 0.12)
      ..quadraticBezierTo(w * 0.32, h * 0.28, w * 0.43, h * 0.54);
    final rightHorn = Path()
      ..moveTo(w * 0.70, h * 0.74)
      ..quadraticBezierTo(w * 0.88, h * 0.46, w * 0.82, h * 0.12)
      ..quadraticBezierTo(w * 0.68, h * 0.28, w * 0.57, h * 0.54);
    final brow = Path()
      ..moveTo(w * 0.26, h * 0.74)
      ..quadraticBezierTo(w * 0.50, h * 0.58, w * 0.74, h * 0.74);
    canvas.drawPath(leftHorn, gold);
    canvas.drawPath(rightHorn, gold);
    canvas.drawPath(brow, gold);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Ben 10 Omnitrix luminous green-black circular badge.
class OmnitrixEmblem extends StatelessWidget {
  const OmnitrixEmblem({super.key, this.size = 22});
  final double size;

  @override
  Widget build(BuildContext context) {
    return CircularMicroBadge(
      size: size,
      backgroundColor: const Color(0xFF151C16),
      child: CustomPaint(
        size: Size.square(size * 0.78),
        painter: _OmnitrixPainter(),
      ),
    );
  }
}

class _OmnitrixPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide / 2;
    canvas.drawCircle(
      c,
      r * 0.84,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.18
        ..color = LiquidGlassTheme.omnitrixGreen,
    );
    final glow = Paint()..color = LiquidGlassTheme.omnitrixGreen;
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - r * 0.58, c.dy - r * 0.45)
        ..lineTo(c.dx - r * 0.04, c.dy)
        ..lineTo(c.dx - r * 0.58, c.dy + r * 0.45)
        ..close(),
      glow,
    );
    canvas.drawPath(
      Path()
        ..moveTo(c.dx + r * 0.58, c.dy - r * 0.45)
        ..lineTo(c.dx + r * 0.04, c.dy)
        ..lineTo(c.dx + r * 0.58, c.dy + r * 0.45)
        ..close(),
      glow,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Thor Mjolnir hammer circular badge.
class MjolnirEmblem extends StatelessWidget {
  const MjolnirEmblem({super.key, this.size = 22});
  final double size;

  @override
  Widget build(BuildContext context) {
    return CircularMicroBadge(
      size: size,
      backgroundColor: LiquidGlassTheme.thorSlate,
      child: CustomPaint(
        size: Size.square(size * 0.68),
        painter: _MjolnirPainter(),
      ),
    );
  }
}

class _MjolnirPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.save();
    canvas.translate(w / 2, h / 2);
    canvas.rotate(-0.55);
    canvas.translate(-w / 2, -h / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.16, h * 0.16, w * 0.68, h * 0.36),
        Radius.circular(w * 0.08),
      ),
      Paint()..color = const Color(0xFFD5E1EE),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.42, h * 0.50, w * 0.16, h * 0.38),
        Radius.circular(w * 0.06),
      ),
      Paint()..color = const Color(0xFF9FB0C4),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Pokémon muted crimson/white scan aperture circular badge.
class PokeballEmblem extends StatelessWidget {
  const PokeballEmblem({super.key, this.size = 22});
  final double size;

  @override
  Widget build(BuildContext context) {
    return CircularMicroBadge(
      size: size,
      backgroundColor: Colors.white,
      child: CustomPaint(
        size: Size.square(size * 0.86),
        painter: _PokeballPainter(),
      ),
    );
  }
}

class _PokeballPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide * 0.48;
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawArc(rect, math.pi, math.pi, true, Paint()..color = LiquidGlassTheme.pokeCrimson);
    canvas.drawArc(rect, 0, math.pi, true, Paint()..color = Colors.white);
    canvas.drawLine(
      Offset(c.dx - r, c.dy),
      Offset(c.dx + r, c.dy),
      Paint()
        ..color = const Color(0xFF1A1F26)
        ..strokeWidth = r * 0.24,
    );
    canvas.drawCircle(c, r * 0.30, Paint()..color = const Color(0xFF1A1F26));
    canvas.drawCircle(c, r * 0.17, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Doctor Doom emerald-steel armor crest circular badge.
class DoomCrestEmblem extends StatelessWidget {
  const DoomCrestEmblem({super.key, this.size = 22});
  final double size;

  @override
  Widget build(BuildContext context) {
    return CircularMicroBadge(
      size: size,
      backgroundColor: LiquidGlassTheme.doomEmerald,
      child: CustomPaint(
        size: Size.square(size * 0.68),
        painter: _DoomPainter(),
      ),
    );
  }
}

class _DoomPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final mask = Path()
      ..moveTo(w * 0.5, h * 0.10)
      ..lineTo(w * 0.82, h * 0.28)
      ..lineTo(w * 0.74, h * 0.76)
      ..lineTo(w * 0.5, h * 0.90)
      ..lineTo(w * 0.26, h * 0.76)
      ..lineTo(w * 0.18, h * 0.28)
      ..close();
    canvas.drawPath(mask, Paint()..color = const Color(0xFFB7C4C0));
    final slit = Paint()
      ..color = const Color(0xFF142420)
      ..strokeWidth = w * 0.10
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.30, h * 0.44), Offset(w * 0.44, h * 0.48), slit);
    canvas.drawLine(Offset(w * 0.70, h * 0.44), Offset(w * 0.56, h * 0.48), slit);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Rainbow circular color picker indicator matching the reference sub-dock.
class RainbowColorWheel extends StatelessWidget {
  const RainbowColorWheel({super.key, this.size = 24});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 4,
          ),
        ],
        gradient: const SweepGradient(
          colors: [
            Color(0xFFFF3B30),
            Color(0xFFFFCC00),
            Color(0xFF34C759),
            Color(0xFF00C7BE),
            Color(0xFF007AFF),
            Color(0xFFAF52DE),
            Color(0xFFFF3B30),
          ],
        ),
      ),
    );
  }
}
