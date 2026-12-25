import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/widgets/settings/search_provider_settings.dart';

void main() {
  /// Hosts the picker with its own state, like the settings screen does.
  Future<List<SearchProviderType>> pumpPicker(
    WidgetTester tester, {
    SearchProviderType initial = SearchProviderType.brave,
    bool hasBraveApiKey = false,
  }) async {
    final changes = <SearchProviderType>[];
    var provider = initial;
    await tester.pumpWidget(MaterialApp(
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
    ));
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
    expect(find.text(SearchProviderSettings.descriptionFor(SearchProviderType.brave)),
        findsOneWidget);
    expect(find.byKey(const Key('googleSlowHint')), findsNothing);
  });

  testWidgets('switching to Google reports it and shows the slow-loading hint',
      (tester) async {
    final changes = await pumpPicker(tester);

    await tester.tap(find.text('Google'));
    await tester.pump();

    expect(changes, [SearchProviderType.google]);
    expect(picker(tester).selected, {SearchProviderType.google});
    expect(find.text(SearchProviderSettings.googleSlowHint), findsOneWidget);
    expect(
      find.text(SearchProviderSettings.switchMessage(
        SearchProviderType.google,
        hasBraveApiKey: false,
      )),
      findsOneWidget,
    );
    expect(find.textContaining('load more slowly'), findsOneWidget);
  });

  testWidgets('switching back to Brave asks for the key when there is none',
      (tester) async {
    final changes =
        await pumpPicker(tester, initial: SearchProviderType.google);
    expect(find.byKey(const Key('googleSlowHint')), findsOneWidget);

    await tester.tap(find.text('Brave'));
    await tester.pump();

    expect(changes, [SearchProviderType.brave]);
    expect(find.byKey(const Key('googleSlowHint')), findsNothing);
    expect(find.text('Switched to Brave Search. Add your Brave API key above, then save.'),
        findsOneWidget);
  });

  testWidgets('with a saved Brave key the message just confirms', (tester) async {
    await pumpPicker(
      tester,
      initial: SearchProviderType.google,
      hasBraveApiKey: true,
    );

    await tester.tap(find.text('Brave'));
    await tester.pump();

    expect(find.text('Switched to Brave Search. Save to apply.'), findsOneWidget);
  });

  testWidgets('tapping the selected provider changes nothing', (tester) async {
    final changes = await pumpPicker(tester);

    await tester.tap(find.text('Brave'));
    await tester.pump();

    expect(changes, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
  });
}
