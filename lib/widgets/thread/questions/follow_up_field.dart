import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../utils/liquid_glass.dart';

class FollowUpField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final ValueChanged<String> onSubmitted;

  const FollowUpField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = TextStyle(color: theme.colorScheme.onSurface);
    final isGlass = LiquidGlass.isAvailable;

    return TextField(
      controller: controller,
      focusNode: focusNode,
      style: isGlass
          ? style.copyWith(fontSize: 17, letterSpacing: -0.4)
          : style,
      decoration: InputDecoration(
        hintText: context.l10n.threadFollowUpHint,
        hintStyle: TextStyle(color: theme.colorScheme.onSurfaceVariant),
        border: InputBorder.none,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(
          horizontal: isGlass ? 12 : 0,
          vertical: 8,
        ),
      ),
      textInputAction: isGlass ? TextInputAction.send : null,
      keyboardType: TextInputType.text,
      minLines: 1,
      maxLines: isGlass ? 4 : 1,
      onSubmitted: (_) => onSubmitted(controller.text),
    );
  }
}
