import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import 'native_part.dart';

class GlassSwitch extends StatelessWidget {
  final bool value;
  final String label;
  final ValueChanged<bool>? onChanged;
  final Widget fallback;

  const GlassSwitch({
    super.key,
    required this.value,
    required this.label,
    required this.onChanged,
    required this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    if (!LiquidGlass.isAvailable) return fallback;

    return SizedBox(
      width: 63,
      height: 28,
      child: NativePart(
        type: 'switch',
        look: {'value': value, 'label': label, 'isEnabled': onChanged != null},
        onChanged: (value) => onChanged?.call(value! as bool),
      ),
    );
  }
}
