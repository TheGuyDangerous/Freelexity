import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../utils/constants.dart';

/// The four looks of the [VoiceCircle].
enum VoiceCircleMode { idle, listening, processing, responding }

/// The assistant's floating voice circle: a translucent black ring around a
/// blue-white orb.
///
/// * idle: the orb breathes with a subtle pulse.
/// * listening: a wave rises from the bottom, deep blue (#0066FF) fading to
///   white, and a ripple around the ring grows with the input [level].
/// * processing: a circular loader runs around the orb.
/// * responding: a gentle, livelier pulse while the answer is spoken.
class VoiceCircle extends StatefulWidget {
  const VoiceCircle({
    super.key,
    required this.mode,
    this.level = 0,
    this.size = defaultSize,
    this.intensity = 1,
    this.onTap,
  });

  static const double defaultSize = 120;

  /// The deep blue of the issue's design.
  static const Color deepBlue = Color(0xFF0066FF);

  /// The outer ring: black at 80 % opacity.
  static const Color ringColor = Color(0xCC000000);

  final VoiceCircleMode mode;

  /// Input loudness from 0 to 1; only used while listening.
  final double level;

  final double size;

  /// How much the circle moves: 1 is the design, 0 keeps it still (only the
  /// colours show the state), 1.5 pulses and ripples more.
  final double intensity;
  final VoidCallback? onTap;

  static String semanticLabelFor(VoiceCircleMode mode, AppLocalizations l10n) {
    switch (mode) {
      case VoiceCircleMode.idle:
        return l10n.assistantCircleIdle(AppConstants.appName);
      case VoiceCircleMode.listening:
        return l10n.assistantCircleListening;
      case VoiceCircleMode.processing:
        return l10n.assistantCircleProcessing;
      case VoiceCircleMode.responding:
        return l10n.assistantCircleResponding;
    }
  }

  /// How much the circle is scaled at pulse progress [t] (0..1), with the
  /// pulse [intensity] (see [VoiceCircle.intensity]).
  static double pulseScale(
    VoiceCircleMode mode,
    double t, {
    double intensity = 1,
  }) {
    final eased = Curves.easeInOut.transform(t.clamp(0.0, 1.0));
    switch (mode) {
      case VoiceCircleMode.idle:
        return 1 - 0.04 * intensity + 0.04 * intensity * eased;
      case VoiceCircleMode.responding:
        return 1 - 0.05 * intensity + 0.10 * intensity * eased;
      case VoiceCircleMode.listening:
      case VoiceCircleMode.processing:
        return 1.0;
    }
  }

  @override
  State<VoiceCircle> createState() => _VoiceCircleState();
}

class _VoiceCircleState extends State<VoiceCircle>
    with TickerProviderStateMixin {
  static const _idlePulse = Duration(milliseconds: 1800);
  static const _respondingPulse = Duration(milliseconds: 900);

  late final AnimationController _pulse = AnimationController(vsync: this);
  late final AnimationController _wave = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  late final AnimationController _rise = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );

  @override
  void initState() {
    super.initState();
    _applyMode(null);
  }

  @override
  void didUpdateWidget(VoiceCircle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mode != widget.mode ||
        (oldWidget.intensity == 0) != (widget.intensity == 0)) {
      _applyMode(oldWidget.mode);
    }
  }

  void _applyMode(VoiceCircleMode? previous) {
    if (widget.intensity <= 0) {
      // Still: no pulse and no wave, the water stands at its level.
      _pulse
        ..stop()
        ..value = 0;
      _wave
        ..stop()
        ..value = 0;
      _rise.value = widget.mode == VoiceCircleMode.listening ? 1 : 0;
      return;
    }
    switch (widget.mode) {
      case VoiceCircleMode.idle:
      case VoiceCircleMode.responding:
        _pulse.duration = widget.mode == VoiceCircleMode.idle
            ? _idlePulse
            : _respondingPulse;
        _pulse.repeat(reverse: true);
        _wave.repeat();
        _rise.value = 0;
      case VoiceCircleMode.listening:
        _pulse
          ..stop()
          ..value = 0;
        _wave.repeat();
        if (previous != VoiceCircleMode.listening) _rise.forward(from: 0);
      case VoiceCircleMode.processing:
        _pulse
          ..stop()
          ..value = 0;
        _wave.stop();
        _rise.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    _wave.dispose();
    _rise.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final ringWidth = size * 0.08;
    final mode = widget.mode;

    return Semantics(
      button: widget.onTap != null,
      label: VoiceCircle.semanticLabelFor(mode, context.l10n),
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox.square(
          dimension: size,
          // Smooths the raw level a little so the ripple does not jitter.
          child: TweenAnimationBuilder<double>(
            tween: Tween(
              end: mode == VoiceCircleMode.listening
                  ? (widget.level * widget.intensity).clamp(0.0, 1.0)
                  : 0,
            ),
            duration: const Duration(milliseconds: 50),
            builder: (context, level, _) => AnimatedBuilder(
              animation: Listenable.merge([_pulse, _wave, _rise]),
              builder: (context, _) => Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  if (mode == VoiceCircleMode.listening)
                    CustomPaint(
                      key: const ValueKey('voice-circle-ripple'),
                      size: Size.square(size),
                      painter: VoiceRipplePainter(
                        level: level,
                        progress: _wave.value,
                      ),
                    ),
                  Transform.scale(
                    key: const ValueKey('voice-circle-pulse'),
                    scale: VoiceCircle.pulseScale(
                      mode,
                      _pulse.value,
                      intensity: widget.intensity,
                    ),
                    child: Container(
                      key: const ValueKey('voice-circle-ring'),
                      width: size,
                      height: size,
                      padding: EdgeInsets.all(ringWidth),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: VoiceCircle.ringColor,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x59000000),
                            blurRadius: 18,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: CustomPaint(
                        key: const ValueKey('voice-circle-orb'),
                        size: Size.square(size - 2 * ringWidth),
                        painter: VoiceOrbPainter(
                          mode: mode,
                          phase: _wave.value,
                          rise: _rise.value,
                          level: level,
                        ),
                      ),
                    ),
                  ),
                  if (mode == VoiceCircleMode.processing)
                    SizedBox.square(
                      dimension: size - ringWidth,
                      child: const CircularProgressIndicator(
                        key: ValueKey('voice-circle-loader'),
                        strokeWidth: 3,
                        color: Colors.white,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints the inner orb: a blue-white gradient, or the rising wave while
/// listening.
class VoiceOrbPainter extends CustomPainter {
  VoiceOrbPainter({
    required this.mode,
    required this.phase,
    required this.rise,
    required this.level,
  });

  final VoiceCircleMode mode;

  /// Wave / gradient animation progress, 0..1 (repeats).
  final double phase;

  /// How far the wave has risen from the bottom since listening began, 0..1.
  final double rise;

  /// Smoothed input level, 0..1.
  final double level;

  /// Darker blue behind the wave so the rising water stays visible.
  static const Color waveBackground = Color(0xFF00296B);

  /// Wave colours from the bottom of the orb to the crest.
  static const List<Color> waveColors = [VoiceCircle.deepBlue, Colors.white];

  /// Height of the water as a share of the orb (0 empty, 1 full).
  double get waterLevel => rise * (0.35 + 0.45 * level);

  /// Wave height as a share of the orb radius.
  double get waveAmplitude => 0.04 + 0.12 * level;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final radius = size.shortestSide / 2;
    final center = rect.center;
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
    );

    if (mode == VoiceCircleMode.listening) {
      canvas.drawRect(rect, Paint()..color = waveBackground);
      _paintWave(canvas, size, radius, phase + 0.5, opacity: 0.45);
      _paintWave(canvas, size, radius, phase, opacity: 1);
    } else {
      final angle = phase * 2 * math.pi;
      final begin = Alignment(math.cos(angle), math.sin(angle));
      canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: begin,
            end: -begin,
            colors: const [
              Colors.white,
              Color(0xFF66A3FF),
              VoiceCircle.deepBlue,
            ],
            stops: const [0, 0.45, 1],
          ).createShader(rect),
      );
    }
    canvas.restore();
  }

  void _paintWave(
    Canvas canvas,
    Size size,
    double radius,
    double wavePhase, {
    required double opacity,
  }) {
    final surface = size.height * (1 - waterLevel);
    final amplitude = radius * waveAmplitude;
    final path = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 2) {
      final y =
          surface +
          amplitude *
              math.sin(2 * math.pi * (x / size.width * 1.5 + wavePhase));
      path.lineTo(x, y);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    final waveRect = Rect.fromLTRB(
      0,
      surface - amplitude,
      size.width,
      size.height,
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            for (final color in waveColors) color.withValues(alpha: opacity),
          ],
        ).createShader(waveRect),
    );
  }

  @override
  bool shouldRepaint(VoiceOrbPainter oldDelegate) =>
      oldDelegate.mode != mode ||
      oldDelegate.phase != phase ||
      oldDelegate.rise != rise ||
      oldDelegate.level != level;
}

/// Paints the listening ripple around the ring; it grows and brightens with
/// the input level.
class VoiceRipplePainter extends CustomPainter {
  VoiceRipplePainter({required this.level, required this.progress});

  /// Smoothed input level, 0..1.
  final double level;

  /// Ripple animation progress, 0..1 (repeats).
  final double progress;

  /// Radius of the steady halo as a share of the ring radius.
  double get haloScale => 1.04 + 0.26 * level;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;

    canvas.drawCircle(
      center,
      radius * haloScale,
      Paint()
        ..color = VoiceCircle.deepBlue.withValues(alpha: 0.18 + 0.32 * level),
    );
    // Two rings travel outwards, half a cycle apart.
    for (var i = 0; i < 2; i++) {
      final t = (progress + i / 2) % 1;
      canvas.drawCircle(
        center,
        radius * (1 + (0.15 + 0.45 * level) * t),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white.withValues(
            alpha: (0.15 + 0.5 * level) * (1 - t),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(VoiceRipplePainter oldDelegate) =>
      oldDelegate.level != level || oldDelegate.progress != progress;
}
