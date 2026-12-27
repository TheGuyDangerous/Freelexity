import 'package:material_ui/material_ui.dart';

Color readableAccent(Color accent, Color background) {
  final isDark = background.computeLuminance() < 0.18;
  var color = HSLColor.fromColor(accent);
  while (_contrast(color.toColor(), background) < 3) {
    final lightness = color.lightness + (isDark ? 0.02 : -0.02);
    color = color.withLightness(lightness.clamp(0, 1));
  }
  return color.toColor();
}

Color textOn(Color accent) =>
    _contrast(Colors.white, accent) >= 2.5 ? Colors.white : Colors.black;

double _contrast(Color color, Color background) {
  final first = color.computeLuminance() + 0.05;
  final second = background.computeLuminance() + 0.05;
  return first > second ? first / second : second / first;
}
