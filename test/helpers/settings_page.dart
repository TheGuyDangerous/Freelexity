import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/l10n/locale_provider.dart';
import 'package:freelexity/screens/settings/settings_screen.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

final Finder braveKeyField = find.widgetWithText(TextField, 'Brave API Key');

Future<void> pumpSettings(
  WidgetTester tester, {
  Locale? locale,
  Widget screen = const SettingsScreen(),
}) async {
  tester.view.physicalSize = const Size(1000, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider(locale)),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, locales, _) => MaterialApp(
          locale: locales.locale,
          localizationsDelegates: L10n.delegates,
          supportedLocales: L10n.supportedLocales,
          builder: L10n.sync,
          home: screen,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

List<String?> snackBarTexts(WidgetTester tester) => tester
    .widgetList<Text>(
      find.descendant(of: find.byType(SnackBar), matching: find.byType(Text)),
    )
    .map((text) => text.data)
    .toList();

Future<void> enableGoogleAndSave(WidgetTester tester) async {
  await tester.tap(find.text('Google'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Save & Validate'));
  await tester.pumpAndSettle();
}

Future<void> openInfoOf(WidgetTester tester, String title) async {
  final tile = find.ancestor(
    of: find.text(title),
    matching: find.byType(SwitchListTile),
  );
  await tester.tap(
    find.descendant(of: tile, matching: find.byType(IconButton)),
  );
  await tester.pumpAndSettle();
}
