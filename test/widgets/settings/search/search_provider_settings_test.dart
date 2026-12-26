import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/widgets/settings/search/search_provider_settings.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/settings/search_provider_settings_page.dart';

void main() {
  SegmentedButton<SearchProviderType> picker(WidgetTester tester) =>
      tester.widget(find.byKey(const Key('searchProviderPicker')));

  testWidgets('offers Brave and Google with Brave selected', (tester) async {
    await pumpProviderSettings(tester);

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
      final changes = await pumpProviderSettings(tester);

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

  testWidgets('tapping the selected provider changes nothing', (tester) async {
    final changes = await pumpProviderSettings(tester);

    await tester.tap(find.text('Brave'));
    await tester.pump();

    expect(changes, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
  });
}
