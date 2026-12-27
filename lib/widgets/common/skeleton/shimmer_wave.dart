import 'package:flutter/widgets.dart';

class ShimmerWave extends InheritedWidget {
  final Animation<double> wave;

  const ShimmerWave({super.key, required this.wave, required super.child});

  static Animation<double> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShimmerWave>()?.wave ??
      kAlwaysDismissedAnimation;

  @override
  bool updateShouldNotify(ShimmerWave oldWidget) => wave != oldWidget.wave;
}
