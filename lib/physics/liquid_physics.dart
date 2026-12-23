import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../theme/liquid_glass_theme.dart';

/// Apple-style mass-spring-damper physics constants:
/// Damping ratio ζ = 0.85, Natural frequency ω = 28 rad/s, mass m = 1.0.
class LiquidSpring {
  LiquidSpring._();

  static const double mass = 1.0;
  static const double naturalFrequency = 28.0; // ω = 28 rad/s
  static const double dampingRatio = 0.85; // ζ = 0.85

  static const double stiffness = mass * naturalFrequency * naturalFrequency; // 784.0
  static final double damping = 2.0 * dampingRatio * math.sqrt(stiffness * mass); // 47.6

  static final SpringDescription description = SpringDescription(
    mass: mass,
    stiffness: stiffness,
    damping: damping,
  );

  static SpringSimulation createSimulation({
    required double start,
    required double end,
    double velocity = 0.0,
  }) {
    return SpringSimulation(description, start, end, velocity);
  }
}

/// Accelerometer-driven zero-gravity tilt offset (x, y in [-1, 1])
/// smoothly damped for subtle micro-shadow shifts.
class ZeroGravityTiltController extends ChangeNotifier {
  Offset _tilt = Offset.zero;
  Offset get tilt => _tilt;

  StreamSubscription<AccelerometerEvent>? _sub;

  void start() {
    if (kIsWeb) return;
    try {
      _sub?.cancel();
      _sub = accelerometerEventStream(
        samplingPeriod: SensorInterval.gameInterval,
      ).listen(
        (event) {
          final targetX = (event.x / 9.8).clamp(-1.0, 1.0);
          final targetY = ((event.y - 4.5) / 9.8).clamp(-1.0, 1.0);
          final next = Offset(
            _tilt.dx + (targetX - _tilt.dx) * 0.12,
            _tilt.dy + (targetY - _tilt.dy) * 0.12,
          );
          if ((next - _tilt).distance > 0.004) {
            _tilt = next;
            notifyListeners();
          }
        },
        onError: (_) {},
      );
    } catch (_) {}
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

/// Bright Icy Frosted Liquid Glass surface with Gaussian blur, crisp white
/// 1px perimeter highlight rim, and soft ambient micro-shadow.
class LiquidGlassSurface extends StatelessWidget {
  const LiquidGlassSurface({
    super.key,
    required this.child,
    this.borderRadius = LiquidGlassTheme.panelRadius,
    this.blurSigma = 28.0,
    this.tintColor = LiquidGlassTheme.glassFill,
    this.refractionColor = LiquidGlassTheme.arcCyanGlow,
    this.refractionOpacity = 0.09,
    this.borderColor = LiquidGlassTheme.highlightRim,
    this.padding,
    this.elevation = 12.0,
    this.tiltOffset = Offset.zero,
    this.width,
    this.height,
    this.showInnerGlow = true,
  });

  final Widget child;
  final double borderRadius;
  final double blurSigma;
  final Color tintColor;
  final Color refractionColor;
  final double refractionOpacity;
  final Color borderColor;
  final EdgeInsetsGeometry? padding;
  final double elevation;
  final Offset tiltOffset;
  final double? width;
  final double? height;
  final bool showInnerGlow;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius),
    );
    final shadowDx = -tiltOffset.dx * 3.5;
    final shadowDy = (elevation * 0.35) + (tiltOffset.dy * 3.0);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: LiquidGlassTheme.shadowTint,
            blurRadius: elevation * 1.45,
            spreadRadius: -1,
            offset: Offset(shadowDx, shadowDy),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.55),
            blurRadius: 1,
            offset: const Offset(0, -0.5),
          ),
        ],
      ),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: shape),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              gradient: LinearGradient(
                begin: Alignment(-0.7 + tiltOffset.dx * 0.2, -1.0),
                end: Alignment(0.7 - tiltOffset.dx * 0.2, 1.0),
                colors: [
                  Color.alphaBlend(
                    Colors.white.withValues(alpha: 0.42),
                    tintColor,
                  ),
                  tintColor,
                  Color.alphaBlend(
                    refractionColor.withValues(alpha: refractionOpacity),
                    tintColor,
                  ),
                ],
                stops: const [0.0, 0.58, 1.0],
              ),
              border: Border.all(color: borderColor, width: 1.0),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Tactile ripple wave expanding across frosted glass on tap.
class LiquidRippleLayer extends StatefulWidget {
  const LiquidRippleLayer({
    super.key,
    required this.child,
    this.onTap,
    this.rippleColor = LiquidGlassTheme.arcCyan,
    this.borderRadius = LiquidGlassTheme.panelRadius,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color rippleColor;
  final double borderRadius;

  @override
  State<LiquidRippleLayer> createState() => _LiquidRippleLayerState();
}

class _LiquidRippleLayerState extends State<LiquidRippleLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Offset _origin = Offset.zero;
  double _scale = 1.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _triggerRipple(TapDownDetails details) {
    setState(() {
      _origin = details.localPosition;
      _scale = 0.965;
    });
    _controller.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: _triggerRipple,
      onTapUp: (_) {
        setState(() => _scale = 1.0);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _scale = 1.0),
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              widget.child,
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      if (_controller.value == 0 || _controller.value == 1) {
                        return const SizedBox.shrink();
                      }
                      return CustomPaint(
                        painter: _WaterRipplePainter(
                          origin: _origin,
                          progress: Curves.easeOutCubic.transform(_controller.value),
                          color: widget.rippleColor,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WaterRipplePainter extends CustomPainter {
  _WaterRipplePainter({
    required this.origin,
    required this.progress,
    required this.color,
  });

  final Offset origin;
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final maxRadius = math.max(size.width, size.height) * 1.1;
    final radius = maxRadius * progress;
    final opacity = (1.0 - progress).clamp(0.0, 1.0);

    canvas.drawCircle(
      origin,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0 + (1.0 - progress) * 2.5
        ..color = color.withValues(alpha: opacity * 0.28),
    );
    canvas.drawCircle(
      origin,
      radius,
      Paint()
        ..style = PaintingStyle.fill
        ..color = color.withValues(alpha: opacity * 0.09),
    );
  }

  @override
  bool shouldRepaint(covariant _WaterRipplePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.origin != origin;
}

/// Spring-animated wrapper using ζ = 0.85, ω = 28 rad/s for floating bars & trays.
class LiquidSpringPosition extends StatefulWidget {
  const LiquidSpringPosition({
    super.key,
    required this.visible,
    required this.hiddenOffset,
    required this.child,
    this.scaleWhenHidden = 0.96,
  });

  final bool visible;
  final Offset hiddenOffset;
  final Widget child;
  final double scaleWhenHidden;

  @override
  State<LiquidSpringPosition> createState() => _LiquidSpringPositionState();
}

class _LiquidSpringPositionState extends State<LiquidSpringPosition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(
      vsync: this,
      value: widget.visible ? 1.0 : 0.0,
    );
  }

  @override
  void didUpdateWidget(covariant LiquidSpringPosition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.visible != widget.visible) {
      _controller.animateWith(
        LiquidSpring.createSimulation(
          start: _controller.value,
          end: widget.visible ? 1.0 : 0.0,
        ),
      );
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
        final t = _controller.value;
        final opacity = t.clamp(0.0, 1.0);
        final offset = Offset.lerp(widget.hiddenOffset, Offset.zero, t) ?? Offset.zero;
        final scale = lerpDouble(widget.scaleWhenHidden, 1.0, t) ?? 1.0;

        return IgnorePointer(
          ignoring: !widget.visible && opacity < 0.05,
          child: Opacity(
            opacity: opacity,
            child: Transform.translate(
              offset: offset,
              child: Transform.scale(scale: scale, child: child),
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}
