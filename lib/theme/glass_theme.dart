import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../app/glass_page_transitions.dart';
import 'readable_accent.dart';

ThemeData glassTheme(ThemeData theme, Color accent) => theme.copyWith(
  pageTransitionsTheme: const GlassPageTransitions(),
  splashFactory: NoSplash.splashFactory,
  cupertinoOverrideTheme: NoDefaultCupertinoThemeData(
    primaryColor: readableAccent(accent, theme.colorScheme.surface),
  ),
);
