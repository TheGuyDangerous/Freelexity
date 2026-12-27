import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../screens/thread/thread_controller.dart';
import '../../services/history/thread_saver.dart';
import '../common/glass/glass_icon_button.dart';
import '../common/glass/glass_symbols.dart';

class SaveThreadButton extends StatelessWidget {
  final ThreadController controller;
  final ThreadSaver saver;

  const SaveThreadButton({
    super.key,
    required this.controller,
    required this.saver,
  });

  Future<void> _save(BuildContext context) async {
    final isSaved = await saver.save();
    if (!context.mounted) return;
    final l10n = context.l10n;
    final message = Text(isSaved ? l10n.threadSaved : l10n.threadSaveFailed);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: message));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final onPressed = controller.canSave ? () => _save(context) : null;

        return GlassIconButton(
          symbol: GlassSymbols.save,
          label: context.l10n.settingsSave,
          onPressed: onPressed,
          fallback: IconButton(
            icon: const Icon(Iconsax.document_download),
            onPressed: onPressed,
          ),
        );
      },
    );
  }
}
