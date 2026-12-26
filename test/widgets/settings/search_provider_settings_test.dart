import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/widgets/settings/search_provider_settings.dart';

import '../../helpers/l10n.dart';

void main() {
  /// Hosts the picker with its own state, like the settings screen does.
  Future<List<SearchProviderType>> pumpPicker(
    WidgetTester tester, {
    SearchProviderType initial = SearchProviderType.brave,
    bool hasBraveApiKey = false,
    Locale locale = L10n.fallbackLocale,
  }) async {
    final changes = <SearchProviderType>[];
    var provider = initial;
    await tester.pumpWidget(
      localizedApp(
        locale: locale,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SearchProviderSettings(
              provider: provider,
              hasBraveApiKey: hasBraveApiKey,
              onChanged: (value) {
                changes.add(value);
                setState(() => provider = value);
              },
            ),
          ),
        ),
      ),
    );
    return changes;
  }

  SegmentedButton<SearchProviderType> picker(WidgetTester tester) =>
      tester.widget(find.byKey(const Key('searchProviderPicker')));

  testWidgets('offers Brave and Google with Brave selected', (tester) async {
    await pumpPicker(tester);

    expect(find.text('Search provider'), findsOneWidget);
    expect(find.text('Brave'), findsOneWidget);
    expect(find.text('Google'), findsOneWidget);
    expect(picker(tester).selected, {SearchProviderType.brave});
    expect(
      find.text(
        SearchProviderSettings.descriptionFor(
          SearchProviderType.brave,
          L10n.fallback,
        ),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('googleSlowHint')), findsNothing);
  });

  testWidgets(
    'switching to Google reports it and shows the slow-loading hint',
    (tester) async {
      final changes = await pumpPicker(tester);

      await tester.tap(find.text('Google'));
      await tester.pump();

      expect(changes, [SearchProviderType.google]);
      expect(picker(tester).selected, {SearchProviderType.google});
      expect(find.text(L10n.fallback.settingsGoogleSlowHint), findsOneWidget);
      expect(
        find.text(
          SearchProviderSettings.switchMessage(
            SearchProviderType.google,
            L10n.fallback,
            hasBraveApiKey: false,
          ),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('load more slowly'), findsOneWidget);
    },
  );

  testWidgets('switching back to Brave asks for the key when there is none', (
    tester,
  ) async {
    final changes = await pumpPicker(
      tester,
      initial: SearchProviderType.google,
    );
    expect(find.byKey(const Key('googleSlowHint')), findsOneWidget);

    await tester.tap(find.text('Brave'));
    await tester.pump();

    expect(changes, [SearchProviderType.brave]);
    expect(find.byKey(const Key('googleSlowHint')), findsNothing);
    expect(
      find.text(
        'Switched to Brave Search. Add your Brave API key above, then save.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('with a saved Brave key the message just confirms', (
    tester,
  ) async {
    await pumpPicker(
      tester,
      initial: SearchProviderType.google,
      hasBraveApiKey: true,
    );

    await tester.tap(find.text('Brave'));
    await tester.pump();

    expect(
      find.text('Switched to Brave Search. Save to apply.'),
      findsOneWidget,
    );
  });

  testWidgets('tapping the selected provider changes nothing', (tester) async {
    final changes = await pumpPicker(tester);

    await tester.tap(find.text('Brave'));
    await tester.pump();

    expect(changes, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
  });

  for (final locale in translatedLocales) {
    testWidgets('speaks ${locale.languageCode} and fits a phone', (
      tester,
    ) async {
      usePhoneSize(tester);
      final strings = stringsFor(locale.languageCode);
      await pumpPicker(tester, locale: locale);

      expect(find.text(strings.settingsSearchProvider), findsOneWidget);
      expect(find.text('Search provider'), findsNothing);
      expect(find.text(strings.settingsBraveDescription), findsOneWidget);

      await tester.tap(find.text('Google'));
      await tester.pumpAndSettle();
      expect(find.text(strings.settingsGoogleDescription), findsOneWidget);
      expect(find.text(strings.settingsGoogleSlowHint), findsOneWidget);
      expect(find.text(strings.settingsSwitchedToGoogle), findsOneWidget);

      await tester.tap(find.text('Brave'));
      await tester.pumpAndSettle();
      expect(
        find.text(strings.settingsSwitchedToBraveNeedsKey),
        findsOneWidget,
      );

      await pumpPicker(
        tester,
        initial: SearchProviderType.google,
        hasBraveApiKey: true,
        locale: locale,
      );
      await tester.tap(find.text('Brave'));
      await tester.pumpAndSettle();
      expect(find.text(strings.settingsSwitchedToBrave), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
