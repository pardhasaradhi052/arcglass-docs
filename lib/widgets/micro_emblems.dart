import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/liquid_glass_theme.dart';

/// Glowing light-blue Iron Man Arc Reactor symbol with subtle pulsing energy rings.
class ArcReactorEmblem extends StatefulWidget {
  const ArcReactorEmblem({
    super.key,
    this.size = 34,
    this.animate = true,
    this.tint = LiquidGlassTheme.arcCyan,
    this.compact = false,
  });

  final double size;
  final bool animate;
  final Color tint;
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
    if (widget.animate) {
      _pulse.repeat(reverse: true);
    }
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
            painter: _ArcReactorPainter(
              pulse: p,
              tint: widget.tint,
              compact: widget.compact,
            ),
          );
        },
      ),
    );
  }
}

class _ArcReactorPainter extends CustomPainter {
  _ArcReactorPainter({
    required this.pulse,
    required this.tint,
    required this.compact,
  });

  final double pulse;
  final Color tint;
  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide / 2;

    // Soft outer pulsing aura
    if (!compact) {
      final aura = Paint()
        ..shader = RadialGradient(
          colors: [
            tint.withValues(alpha: 0.35 + pulse * 0.25),
            tint.withValues(alpha: 0.08),
            Colors.transparent,
          ],
          stops: const [0.25, 0.65, 1.0],
        ).createShader(Rect.fromCircle(center: c, radius: r * (1.05 + pulse * 0.14)));
      canvas.drawCircle(c, r * (1.05 + pulse * 0.14), aura);
    }

    // Outer metallic ring
    canvas.drawCircle(
      c,
      r * 0.80,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.10
        ..color = tint.withValues(alpha: 0.65),
    );

    // 10 radial coils
    final coilPaint = Paint()
      ..strokeWidth = r * 0.085
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.88);
    for (int i = 0; i < 10; i++) {
      final angle = (i / 10) * math.pi * 2 - math.pi / 2;
      final p1 = c + Offset(math.cos(angle), math.sin(angle)) * (r * 0.48);
      final p2 = c + Offset(math.cos(angle), math.sin(angle)) * (r * 0.72);
      canvas.drawLine(p1, p2, coilPaint);
    }

    // Mid luminous ring
    canvas.drawCircle(
      c,
      r * 0.42,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.08
        ..color = tint.withValues(alpha: 0.90),
    );

    // Inner core
    canvas.drawCircle(
      c,
      r * (0.24 + pulse * 0.04),
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white,
            tint.withValues(alpha: 0.95),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r * 0.28)),
    );
  }

  @override
  bool shouldRepaint(covariant _ArcReactorPainter oldDelegate) =>
      oldDelegate.pulse != pulse || oldDelegate.tint != tint;
}

/// Loki horned-helm micro-emblem (royal emerald & antique gold) for Draw / Create.
class LokiHelmEmblem extends StatelessWidget {
  const LokiHelmEmblem({super.key, this.size = 18});
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _LokiHelmPainter());
  }
}

class _LokiHelmPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final gold = Paint()
      ..color = LiquidGlassTheme.lokiGold
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.13
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fill = Paint()
      ..color = LiquidGlassTheme.lokiEmerald.withValues(alpha: 0.9)
      ..style = PaintingStyle.fill;

    // Subtle emerald rune diamond at center
    final diamond = Path()
      ..moveTo(w * 0.5, h * 0.44)
      ..lineTo(w * 0.66, h * 0.66)
      ..lineTo(w * 0.5, h * 0.88)
      ..lineTo(w * 0.34, h * 0.66)
      ..close();
    canvas.drawPath(diamond, fill);

    // Sweeping iconic horned helm silhouette
    final leftHorn = Path()
      ..moveTo(w * 0.32, h * 0.68)
      ..quadraticBezierTo(w * 0.16, h * 0.44, w * 0.20, h * 0.14)
      ..quadraticBezierTo(w * 0.30, h * 0.26, w * 0.42, h * 0.50);
    final rightHorn = Path()
      ..moveTo(w * 0.68, h * 0.68)
      ..quadraticBezierTo(w * 0.84, h * 0.44, w * 0.80, h * 0.14)
      ..quadraticBezierTo(w * 0.70, h * 0.26, w * 0.58, h * 0.50);
    final brow = Path()
      ..moveTo(w * 0.28, h * 0.68)
      ..quadraticBezierTo(w * 0.50, h * 0.54, w * 0.72, h * 0.68);

    canvas.drawPath(leftHorn, gold);
    canvas.drawPath(rightHorn, gold);
    canvas.drawPath(brow, gold);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Ben 10 Omnitrix circular emerald hourglass emblem.
class OmnitrixEmblem extends StatelessWidget {
  const OmnitrixEmblem({super.key, this.size = 18});
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _OmnitrixPainter());
  }
}

class _OmnitrixPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide / 2;

    canvas.drawCircle(c, r * 0.92, Paint()..color = const Color(0xFF0A1410));
    canvas.drawCircle(
      c,
      r * 0.84,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.15
        ..color = LiquidGlassTheme.omnitrixGreen.withValues(alpha: 0.9),
    );

    final leftTri = Path()
      ..moveTo(c.dx - r * 0.56, c.dy - r * 0.42)
      ..lineTo(c.dx - r * 0.04, c.dy)
      ..lineTo(c.dx - r * 0.56, c.dy + r * 0.42)
      ..close();
    final rightTri = Path()
      ..moveTo(c.dx + r * 0.56, c.dy - r * 0.42)
      ..lineTo(c.dx + r * 0.04, c.dy)
      ..lineTo(c.dx + r * 0.56, c.dy + r * 0.42)
      ..close();

    final glow = Paint()..color = LiquidGlassTheme.omnitrixGreen;
    canvas.drawPath(leftTri, glow);
    canvas.drawPath(rightTri, glow);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Spider-Man subtle crimson web micro-badge.
class SpiderWebEmblem extends StatelessWidget {
  const SpiderWebEmblem({super.key, this.size = 18});
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _SpiderPainter());
  }
}

class _SpiderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide / 2;
    final p = Paint()
      ..color = LiquidGlassTheme.spideyCrimson
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.13
      ..strokeCap = StrokeCap.round;

    // Body
    canvas.drawOval(
      Rect.fromCenter(center: c, width: r * 0.48, height: r * 0.62),
      Paint()..color = LiquidGlassTheme.spideyCrimson,
    );
    // Legs
    for (final side in [-1.0, 1.0]) {
      canvas.drawLine(c + Offset(side * r * 0.2, -r * 0.15),
          c + Offset(side * r * 0.72, -r * 0.48), p);
      canvas.drawLine(c + Offset(side * r * 0.24, 0),
          c + Offset(side * r * 0.80, -r * 0.05), p);
      canvas.drawLine(c + Offset(side * r * 0.22, r * 0.15),
          c + Offset(side * r * 0.72, r * 0.48), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Thor Mjolnir hammer micro-badge.
class MjolnirEmblem extends StatelessWidget {
  const MjolnirEmblem({super.key, this.size = 18});
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _MjolnirPainter());
  }
}

class _MjolnirPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final head = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.16, h * 0.16, w * 0.68, h * 0.36),
      Radius.circular(w * 0.08),
    );
    canvas.drawRRect(
      head,
      Paint()..color = LiquidGlassTheme.thorStorm,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.43, h * 0.50, w * 0.14, h * 0.38),
        Radius.circular(w * 0.05),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.85),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Pokémon muted crimson/white scan aperture micro-badge.
class PokeballEmblem extends StatelessWidget {
  const PokeballEmblem({super.key, this.size = 18});
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _PokeballPainter());
  }
}

class _PokeballPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide * 0.44;
    final rect = Rect.fromCircle(center: c, radius: r);

    canvas.drawArc(
      rect,
      math.pi,
      math.pi,
      true,
      Paint()..color = LiquidGlassTheme.pokeCrimson,
    );
    canvas.drawArc(
      rect,
      0,
      math.pi,
      true,
      Paint()..color = Colors.white.withValues(alpha: 0.90),
    );
    canvas.drawLine(
      Offset(c.dx - r, c.dy),
      Offset(c.dx + r, c.dy),
      Paint()
        ..color = const Color(0xFF141820)
        ..strokeWidth = r * 0.24,
    );
    canvas.drawCircle(c, r * 0.30, Paint()..color = const Color(0xFF141820));
    canvas.drawCircle(c, r * 0.17, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Doctor Doom emerald-steel armor crest micro-badge.
class DoomCrestEmblem extends StatelessWidget {
  const DoomCrestEmblem({super.key, this.size = 18});
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _DoomPainter());
  }
}

class _DoomPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final shield = Path()
      ..moveTo(w * 0.5, h * 0.10)
      ..lineTo(w * 0.84, h * 0.26)
      ..lineTo(w * 0.78, h * 0.68)
      ..lineTo(w * 0.5, h * 0.90)
      ..lineTo(w * 0.22, h * 0.68)
      ..lineTo(w * 0.16, h * 0.26)
      ..close();

    canvas.drawPath(
      shield,
      Paint()..color = LiquidGlassTheme.doomEmerald.withValues(alpha: 0.92),
    );
    canvas.drawPath(
      shield,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.08
        ..color = LiquidGlassTheme.doomSteel,
    );
    // Steel mask slits
    canvas.drawLine(
      Offset(w * 0.32, h * 0.44),
      Offset(w * 0.45, h * 0.48),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..strokeWidth = w * 0.09
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(w * 0.68, h * 0.44),
      Offset(w * 0.55, h * 0.48),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..strokeWidth = w * 0.09
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
