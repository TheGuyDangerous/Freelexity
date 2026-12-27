import 'package:material_ui/material_ui.dart';

import 'library_message_button.dart';
import 'library_message_icon.dart';

class LibraryMessage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  final String? hint;
  final String buttonText;
  final int buttonTab;

  const LibraryMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    this.hint,
    required this.buttonText,
    required this.buttonTab,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final textColor = theme.colorScheme.onSurface;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LibraryMessageIcon(icon: icon),
            const SizedBox(height: 24),
            Text(
              title,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              text,
              style: textTheme.bodyLarge?.copyWith(
                color: textColor.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
            if (hint != null) ...[
              const SizedBox(height: 16),
              Text(
                hint!,
                style: textTheme.bodyMedium?.copyWith(
                  color: textColor.withValues(alpha: 0.6),
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 32),
            LibraryMessageButton(text: buttonText, tab: buttonTab),
          ],
        ),
      ),
    );
  }
}
