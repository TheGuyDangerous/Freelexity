import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'readable_accent.dart';

ThemeData groupedTheme(BuildContext context) {
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;
  final text = theme.textTheme;
  final isDark = theme.brightness == Brightness.dark;
  final page = isDark ? scheme.surface : scheme.surfaceContainer;
  final accent = CupertinoTheme.of(context).primaryColor;
  final row = text.titleMedium?.copyWith(
    fontSize: 17,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.4,
  );

  return theme.copyWith(
    scaffoldBackgroundColor: page,
    colorScheme: scheme.copyWith(
      primary: accent,
      onPrimary: textOn(accent),
      surface: isDark
          ? scheme.surfaceContainerHigh
          : scheme.surfaceContainerLowest,
    ),
    textTheme: text.copyWith(
      titleMedium: row,
      bodyLarge: row,
      bodyMedium: text.bodyMedium?.copyWith(fontSize: 15, letterSpacing: -0.2),
      bodySmall: text.bodySmall?.copyWith(fontSize: 13, letterSpacing: -0.1),
    ),
    appBarTheme: theme.appBarTheme.copyWith(
      backgroundColor: Colors.transparent,
      systemOverlayStyle: isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      titleTextStyle: row?.copyWith(fontWeight: FontWeight.w600),
    ),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 16),
      horizontalTitleGap: 12,
      minVerticalPadding: 10,
    ),
  );
}
