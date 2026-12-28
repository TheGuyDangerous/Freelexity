import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import 'native_part.dart';

class GlassProgress extends StatelessWidget {
  final double? value;
  final Widget fallback;

  const GlassProgress({super.key, required this.value, required this.fallback});

  @override
  Widget build(BuildContext context) {
    if (!LiquidGlass.isAvailable) return fallback;
    if (value == null) {
      return const Align(
        alignment: AlignmentDirectional.centerStart,
        child: CircularProgressIndicator.adaptive(),
      );
    }

    return SizedBox(
      height: 6,
      child: NativePart(type: 'progress', look: {'value': value}),
    );
  }
}
