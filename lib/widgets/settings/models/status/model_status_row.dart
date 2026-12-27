import 'package:material_ui/material_ui.dart';

import '../../../../utils/liquid_glass.dart';

import '../../common/muted_style.dart';

class ModelStatusRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Key valueKey;

  const ModelStatusRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.valueKey,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          SizedBox(
            width: LiquidGlass.isAvailable
                ? MediaQuery.textScalerOf(context).scale(108)
                : 104,
            child: Text(label, style: theme.textTheme.bodyMedium),
          ),
          Expanded(
            child: Text(
              value,
              key: valueKey,
              style: mutedStyle(theme, theme.textTheme.bodyMedium),
            ),
          ),
        ],
      ),
    );
  }
}
