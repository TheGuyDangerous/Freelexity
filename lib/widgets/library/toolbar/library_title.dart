import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';

class LibraryTitle extends StatelessWidget {
  const LibraryTitle({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        context.l10n.libraryTitle,
        style: theme.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
