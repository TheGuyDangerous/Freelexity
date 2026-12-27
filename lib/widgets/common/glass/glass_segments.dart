import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import 'native_part.dart';

class GlassSegments extends StatelessWidget {
  final List<String> titles;
  final int selected;
  final ValueChanged<int>? onChanged;
  final Widget fallback;

  const GlassSegments({
    super.key,
    required this.titles,
    required this.selected,
    required this.onChanged,
    required this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    if (!LiquidGlass.isAvailable) return fallback;
    final size = MediaQuery.textScalerOf(context).scale(13);

    return SizedBox(
      height: size + 21,
      child: NativePart(
        type: 'segments',
        look: {
          'titles': titles,
          'selected': selected,
          'size': size,
          'isEnabled': onChanged != null,
        },
        onChanged: (index) => onChanged?.call(index! as int),
      ),
    );
  }
}
