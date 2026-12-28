import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../utils/liquid_glass.dart';

class SearchField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String> onSubmitted;

  const SearchField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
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
        hintText: context.l10n.searchHint,
        hintStyle: TextStyle(color: theme.colorScheme.onSurfaceVariant),
        border: InputBorder.none,
        contentPadding: EdgeInsets.symmetric(
          horizontal: isGlass ? 12 : 0,
          vertical: 8,
        ),
        isDense: true,
      ),
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      minLines: 1,
      maxLines: 4,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
    );
  }
}
