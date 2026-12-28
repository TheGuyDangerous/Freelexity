import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../app/glass_page_transitions.dart';
import 'readable_accent.dart';

ThemeData glassTheme(ThemeData theme, Color seed) {
  final accent = readableAccent(seed, theme.colorScheme.surface);

  return theme.copyWith(
    pageTransitionsTheme: const GlassPageTransitions(),
    splashFactory: NoSplash.splashFactory,
    cupertinoOverrideTheme: NoDefaultCupertinoThemeData(primaryColor: accent),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: accent,
      selectionColor: accent.withValues(alpha: 0.3),
      selectionHandleColor: accent,
    ),
  );
}
