import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../sparkle_logo.dart';

class SearchWelcome extends StatelessWidget {
  const SearchWelcome({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SparkleLogo(size: 64, color: Color(0xFF7EB6FF)),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              context.l10n.searchTagline,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
