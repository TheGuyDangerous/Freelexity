import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../screens/thread/thread_controller.dart';
import '../../services/history/thread_saver.dart';
import '../common/glass/glass_icon_button.dart';
import '../common/glass/glass_symbols.dart';
import 'save_thread_button.dart';

class ThreadAppBar extends StatelessWidget {
  final ThreadController controller;
  final VoidCallback onClose;
  final ThreadSaver saver;

  const ThreadAppBar({
    super.key,
    required this.controller,
    required this.onClose,
    required this.saver,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBar(
      leadingWidth: GlassIconButton.barWidth,
      actionsPadding: GlassIconButton.barPadding,
      leading: GlassIconButton(
        symbol: GlassSymbols.close,
        label: context.l10n.dialogClose,
        onPressed: onClose,
        fallback: IconButton(
          icon: const Icon(Iconsax.close_square),
          onPressed: onClose,
        ),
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
      actions: [SaveThreadButton(controller: controller, saver: saver)],
    );
  }
}
