import 'package:material_ui/material_ui.dart';

TextStyle? mutedStyle(ThemeData theme, TextStyle? style) {
  return style?.copyWith(
    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
  );
}
