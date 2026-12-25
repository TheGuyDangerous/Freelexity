import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/screens/settings/settings_screen.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The settings screen wraps its ListTiles in coloured Containers, which
/// newer Flutter versions flag with a debug-only assertion. That predates
/// this test and does not affect what it checks, so only that one message
/// is ignored while [body] runs.
Future<void> ignoringListTileDecorationWarning(
  Future<void> Function() body,
) async {
  final original = FlutterError.onError;
  FlutterError.onError = (details) {
    if (details.exceptionAsString().contains(
          'ListTile background color or ink splashes may be invisible',
        )) {
      return;
    }
    original?.call(details);
  };
  try {
    await body();
  } finally {
    FlutterError.onError = original;
  }
}

void main() {
  Future<void> pumpSettings(WidgetTester tester) async {
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const MaterialApp(home: SettingsScreen()),
    ));
    await tester.pumpAndSettle();
  }

  final braveKeyField = find.widgetWithText(TextField, 'Brave API Key');

  Set<SearchProviderType> selectedProvider(WidgetTester tester) => tester
      .widget<SegmentedButton<SearchProviderType>>(
          find.byKey(const Key('searchProviderPicker')))
      .selected;

  testWidgets('existing useGoogleSearch users see Google selected',
      (tester) async {
    SharedPreferences.setMockInitialValues({'useGoogleSearch': true});
    await ignoringListTileDecorationWarning(() async {
      await pumpSettings(tester);

      expect(selectedProvider(tester), {SearchProviderType.google});
      expect(braveKeyField, findsNothing);
      expect(find.byKey(const Key('googleSlowHint')), findsOneWidget);
      expect(find.text('Enable Image Search'), findsOneWidget);
    });
  });

  testWidgets('the Brave key field only shows while Brave is selected',
      (tester) async {
    SharedPreferences.setMockInitialValues({'braveApiKey': 'saved-key'});
    await ignoringListTileDecorationWarning(() async {
      await pumpSettings(tester);

      expect(selectedProvider(tester), {SearchProviderType.brave});
      expect(braveKeyField, findsOneWidget);

      await tester.ensureVisible(find.text('Google'));
      await tester.tap(find.text('Google'));
      await tester.pump();

      expect(selectedProvider(tester), {SearchProviderType.google});
      expect(braveKeyField, findsNothing);
      expect(find.text('You have unsaved changes'), findsOneWidget);
      expect(find.textContaining('Switched to Google Search'), findsOneWidget);

      await tester.ensureVisible(find.text('Brave'));
      await tester.tap(find.text('Brave'));
      await tester.pump();

      expect(braveKeyField, findsOneWidget);
      expect(find.text('Switched to Brave Search. Save to apply.'),
          findsOneWidget);
    });
  });
}
