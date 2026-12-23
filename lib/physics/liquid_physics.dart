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

  /// k = m * ω² = 784.0
  static const double stiffness = mass * naturalFrequency * naturalFrequency;

  /// c = 2 * ζ * sqrt(k * m) = 47.6
  static final double damping =
      2.0 * dampingRatio * math.sqrt(stiffness * mass);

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

  /// Spring curve approximation for implicit animations.
  static const Duration fastDuration = Duration(milliseconds: 280);
  static const Duration panelDuration = Duration(milliseconds: 380);
  static const Curve springCurve = Curves.easeOutCubic;
}

/// Provides normalized zero-gravity tilt offset (x, y in [-1, 1]) driven by
/// device accelerometer on Android/iOS, smoothly damped for micro-shadow shifts.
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
          // Smooth low-pass filter to emulate zero-gravity suspension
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
    } catch (_) {
      // Sensor unavailable (e.g., emulator/desktop) — stays softly centered.
    }
  }

  void setSimulatedTilt(Offset offset) {
    final clamped = Offset(
      offset.dx.clamp(-1.0, 1.0),
      offset.dy.clamp(-1.0, 1.0),
    );
    if ((clamped - _tilt).distance > 0.002) {
      _tilt = clamped;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

/// Real-time frosted satin Liquid Glass surface with:
/// - Gaussian blur (radius 35dp)
/// - Satin matte tint & subtle cyan/custom ambient refraction
/// - 1dp perimeter translucent highlight rim + faint internal glow
/// - Continuous squircle/pill geometry
/// - Micro-shadow shifted softly by accelerometer tilt
class LiquidGlassSurface extends StatelessWidget {
  const LiquidGlassSurface({
    super.key,
    required this.child,
    this.borderRadius = LiquidGlassTheme.panelRadius,
    this.blurSigma = 35.0,
    this.tintColor = LiquidGlassTheme.glassFillDark,
    this.refractionColor = LiquidGlassTheme.arcCyan,
    this.refractionOpacity = 0.08,
    this.borderColor = LiquidGlassTheme.highlightRim,
    this.padding,
    this.elevation = 16.0,
    this.tiltOffset = Offset.zero,
    this.width,
    this.height,
    this.shadowColor,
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
  final Color? shadowColor;
  final bool showInnerGlow;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius),
    );
    final shadowDx = -tiltOffset.dx * 7.0;
    final shadowDy = (elevation * 0.35) + (tiltOffset.dy * 6.0);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: (shadowColor ?? Colors.black).withValues(alpha: 0.36),
            blurRadius: elevation * 1.6,
            spreadRadius: -2,
            offset: Offset(shadowDx, shadowDy),
          ),
          BoxShadow(
            color: refractionColor.withValues(alpha: refractionOpacity * 0.65),
            blurRadius: 18,
            spreadRadius: -4,
            offset: Offset(tiltOffset.dx * 4, tiltOffset.dy * 4),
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
                begin: Alignment(-0.8 + tiltOffset.dx * 0.25, -1.0),
                end: Alignment(0.8 - tiltOffset.dx * 0.25, 1.0),
                colors: [
                  Color.alphaBlend(
                    refractionColor.withValues(alpha: refractionOpacity * 1.35),
                    tintColor,
                  ),
                  tintColor,
                  Color.alphaBlend(
                    Colors.white.withValues(alpha: showInnerGlow ? 0.04 : 0.0),
                    tintColor,
                  ),
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
              border: Border.all(
                color: borderColor,
                width: 1.0,
              ),
            ),
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                if (showInnerGlow)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(borderRadius),
                          gradient: RadialGradient(
                            center: Alignment(
                              -0.65 + tiltOffset.dx * 0.35,
                              -0.85 + tiltOffset.dy * 0.25,
                            ),
                            radius: 1.15,
                            colors: [
                              refractionColor.withValues(
                                alpha: refractionOpacity * 1.15,
                              ),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Interactive elastic ripple wave expanding outward across frosted glass
/// like water tension when tapped.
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
      duration: const Duration(milliseconds: 580),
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

  void _release() {
    setState(() => _scale = 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: _triggerRipple,
      onTapUp: (_) {
        _release();
        widget.onTap?.call();
      },
      onTapCancel: _release,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 140),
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
                          progress: Curves.easeOutCubic.transform(
                            _controller.value,
                          ),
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
    final maxRadius = math.max(size.width, size.height) * 1.15;
    final radius = maxRadius * progress;
    final opacity = (1.0 - progress).clamp(0.0, 1.0);

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0 + (1.0 - progress) * 4.0
      ..color = color.withValues(alpha: opacity * 0.42);
    canvas.drawCircle(origin, radius, ringPaint);

    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: opacity * 0.14),
          color.withValues(alpha: opacity * 0.08),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: origin, radius: math.max(1, radius)));
    canvas.drawCircle(origin, radius, fillPaint);
  }

  @override
  bool shouldRepaint(covariant _WaterRipplePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.origin != origin;
  }
}

/// A spring-animated wrapper using ζ = 0.85, ω = 28 rad/s for floating
/// panels and interactive trays.
class LiquidSpringPosition extends StatefulWidget {
  const LiquidSpringPosition({
    super.key,
    required this.visible,
    required this.hiddenOffset,
    required this.child,
    this.scaleWhenHidden = 0.94,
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
      final target = widget.visible ? 1.0 : 0.0;
      _controller.animateWith(
        LiquidSpring.createSimulation(
          start: _controller.value,
          end: target,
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
        final clampedOpacity = t.clamp(0.0, 1.0);
        final offset = Offset.lerp(widget.hiddenOffset, Offset.zero, t) ?? Offset.zero;
        final scale = lerpDouble(widget.scaleWhenHidden, 1.0, t) ?? 1.0;

        return IgnorePointer(
          ignoring: !widget.visible && clampedOpacity < 0.05,
          child: Opacity(
            opacity: clampedOpacity,
            child: Transform.translate(
              offset: offset,
              child: Transform.scale(
                scale: scale,
                child: child,
              ),
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}
