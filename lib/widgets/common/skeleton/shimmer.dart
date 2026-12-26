import 'package:material_ui/material_ui.dart';

import '../../../utils/reduced_motion.dart';

class Shimmer extends StatefulWidget {
  final bool isActive;
  final Widget child;

  const Shimmer({super.key, required this.isActive, required this.child});

  static Animation<double>? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ShimmerWave>()?.wave;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _wave = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _startOrStop();
  }

  @override
  void didUpdateWidget(Shimmer oldWidget) {
    super.didUpdateWidget(oldWidget);
    _startOrStop();
  }

  void _startOrStop() {
    final shouldMove = widget.isActive && !isMotionReduced(context);
    if (shouldMove && !_wave.isAnimating) _wave.repeat();
    if (!shouldMove) _wave.reset();
  }

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ShimmerWave(wave: _wave, child: widget.child);
  }
}

class _ShimmerWave extends InheritedWidget {
  final Animation<double> wave;

  const _ShimmerWave({required this.wave, required super.child});

  @override
  bool updateShouldNotify(_ShimmerWave oldWidget) => wave != oldWidget.wave;
}
