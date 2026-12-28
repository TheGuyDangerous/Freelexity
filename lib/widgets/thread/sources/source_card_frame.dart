import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';

class SourceCardFrame extends StatelessWidget {
  final int number;
  final Widget icon;
  final Widget title;
  final Widget site;
  final Widget? picture;

  const SourceCardFrame({
    super.key,
    required this.number,
    required this.icon,
    required this.title,
    required this.site,
    this.picture,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: 264,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(LiquidGlass.isAvailable ? 16 : 12),
      ),
      child: Row(
        children: [
          Text('$number', style: theme.textTheme.labelMedium),
          const SizedBox(width: 8),
          icon,
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [title, const SizedBox(height: 4), site],
            ),
          ),
          if (picture != null) ...[const SizedBox(width: 8), picture!],
        ],
      ),
    );
  }
}
