import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';

class FollowUpInput extends StatelessWidget {
  final Widget? modelButton;
  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;
  final bool isAnswering;

  const FollowUpInput({
    super.key,
    this.modelButton,
    required this.controller,
    required this.onSubmitted,
    this.isAnswering = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: controller,
            style: TextStyle(color: theme.colorScheme.onSurface),
            decoration: InputDecoration(
              hintText: context.l10n.threadFollowUpHint,
              hintStyle: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              border: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
            ),
            onSubmitted: (_) => onSubmitted(controller.text),
          ),
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: modelButton,
                ),
              ),
              if (isAnswering)
                const SizedBox.square(
                  dimension: 48,
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else
                IconButton(
                  icon: Icon(Iconsax.send_1, color: theme.colorScheme.primary),
                  onPressed: () => onSubmitted(controller.text),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
