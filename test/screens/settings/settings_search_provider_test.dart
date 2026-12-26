import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_result.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/settings/settings_page.dart';

void main() {
  Set<SearchProviderType> selectedProvider(WidgetTester tester) => tester
      .widget<SegmentedButton<SearchProviderType>>(
        find.byKey(const Key('searchProviderPicker')),
      )
      .selected;

  testWidgets('existing useGoogleSearch users see Google selected', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'useGoogleSearch': true});
    await pumpSettings(tester);

    expect(selectedProvider(tester), {SearchProviderType.google});
    expect(braveKeyField, findsNothing);
    expect(find.byKey(const Key('googleSlowHint')), findsOneWidget);
    expect(find.text('Enable Image Search'), findsOneWidget);
  });

  testWidgets('the Brave key field only shows while Brave is selected', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'braveApiKey': 'saved-key'});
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
    expect(
      find.text('Switched to Brave Search. Save to apply.'),
      findsOneWidget,
    );
  });
}
