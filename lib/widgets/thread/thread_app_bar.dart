import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../screens/thread/thread_controller.dart';

class ThreadAppBar extends StatelessWidget {
  final ThreadController controller;
  final VoidCallback onClose;
  final VoidCallback onSave;

  const ThreadAppBar({
    super.key,
    required this.controller,
    required this.onClose,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBar(
      leading: IconButton(
        icon: const Icon(Iconsax.close_square),
        onPressed: onClose,
      ),
      title: Text(
        context.l10n.threadTitle,
        style: const TextStyle(
          fontFamily: 'Raleway',
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
      foregroundColor: theme.textTheme.bodyLarge?.color,
      elevation: 0,
      actions: [
        ListenableBuilder(
          listenable: controller,
          builder: (context, child) => IconButton(
            icon: const Icon(Iconsax.document_download),
            onPressed: controller.canSave ? onSave : null,
          ),
        ),
      ],
    );
  }
}
