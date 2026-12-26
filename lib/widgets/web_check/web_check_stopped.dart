import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import 'web_check_texts.dart';

class WebCheckStopped extends StatelessWidget {
  final WebCheckTexts texts;
  final VoidCallback onOpenInBrowser;
  final VoidCallback onTryLater;

  const WebCheckStopped({
    super.key,
    required this.texts,
    required this.onOpenInBrowser,
    required this.onTryLater,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Iconsax.coffee, size: 40, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(
                texts.stoppedTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              texts.stoppedMessage,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: onOpenInBrowser,
              child: Text(texts.openInBrowser),
            ),
            const SizedBox(height: 8),
            TextButton(onPressed: onTryLater, child: Text(texts.tryLater)),
          ],
        ),
      ),
    );
  }
}
