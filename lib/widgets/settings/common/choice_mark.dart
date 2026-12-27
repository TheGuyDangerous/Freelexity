import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';

class ChoiceMark extends StatelessWidget {
  final bool isSelected;

  const ChoiceMark({super.key, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (LiquidGlass.isAvailable) {
      return Icon(
        Icons.check_rounded,
        color: isSelected ? scheme.primary : Colors.transparent,
      );
    }

    return Icon(
      isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
      color: isSelected ? scheme.primary : scheme.outline,
    );
  }
}
