import 'package:material_ui/material_ui.dart';

class SourceCardFrame extends StatelessWidget {
  final Widget icon;
  final Widget title;
  final Widget site;
  final Widget? picture;

  const SourceCardFrame({
    super.key,
    required this.icon,
    required this.title,
    required this.site,
    this.picture,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: 240,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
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
