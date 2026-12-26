import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';

Widget themedApp(Widget home, {Locale locale = L10n.fallbackLocale}) {
  return ChangeNotifierProvider(
    create: (_) => ThemeProvider(),
    child: localizedApp(locale: locale, home: home),
  );
}
