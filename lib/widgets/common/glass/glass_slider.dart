import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import 'native_part.dart';

class GlassSlider extends StatelessWidget {
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final String label;
  final ValueChanged<double>? onChanged;
  final Widget fallback;

  const GlassSlider({
    super.key,
    required this.value,
    required this.label,
    required this.onChanged,
    required this.fallback,
    this.min = 0,
    this.max = 1,
    this.divisions,
  });

  double _onStep(double value) {
    final steps = divisions;
    if (steps == null) return value;
    final range = max - min;
    return min + ((value - min) / range * steps).round() / steps * range;
  }

  @override
  Widget build(BuildContext context) {
    if (!LiquidGlass.isAvailable) return fallback;

    return SizedBox(
      height: 44,
      child: NativePart(
        type: 'slider',
        look: {
          'value': value,
          'min': min,
          'max': max,
          'divisions': divisions,
          'label': label,
          'isEnabled': onChanged != null,
        },
        onChanged: (value) => onChanged?.call(_onStep(value! as double)),
      ),
    );
  }
}
