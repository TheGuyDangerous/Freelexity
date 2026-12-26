import 'package:material_ui/material_ui.dart';

class ClaudeKeyMessage extends StatelessWidget {
  final String text;
  final bool isGood;

  const ClaudeKeyMessage({super.key, required this.text, required this.isGood});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Text(
          text,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: isGood ? theme.colorScheme.primary : theme.colorScheme.error,
          ),
        ),
      ),
    );
  }
}
