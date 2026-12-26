import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/services/search/search_exceptions.dart';
import 'package:freelexity/widgets/search/check/google_check_host.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app/pump.dart';
import '../../../helpers/google/fake_google_browser.dart';
import '../../../helpers/google/google_pages.dart';
import '../../../helpers/l10n/l10n.dart';

void main() {
  late FakeGoogleBrowser browser;

  setUp(() => browser = FakeGoogleBrowser());

  Future<Future<List<SearchResult>>> search(WidgetTester tester) async {
    await tester.pumpWidget(
      localizedApp(
        home: GoogleCheckHost(
          google: browser.service,
          child: const Text('home'),
        ),
      ),
    );
    final results = browser.service.search('jaguar');
    results.ignore();
    await pumpUntil(tester, () => find.text('Cancel').evaluate().isNotEmpty);
    await tester.pump(const Duration(milliseconds: 250));
    return results;
  }

  testWidgets('shows the page that made the search and goes on after it', (
    tester,
  ) async {
    browser.pages.addAll([checkPage(isNew: true), checkPage(), resultsPage()]);
    final results = await search(tester);
    expect(find.byKey(const Key('googlePage')), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('googlePage')), findsNothing);
    expect(await results, hasLength(5));
    expect(browser.opened, hasLength(1));
  });

  testWidgets('Cancel ends the search', (tester) async {
    browser.pages.add(checkPage());
    final results = await search(tester);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await expectLater(results, throwsA(isA<SearchCheckLeftException>()));
  });

  testWidgets('a closed host shows nothing any more', (tester) async {
    browser.pages.add(checkPage());
    await search(tester);
    await tester.pumpWidget(const SizedBox());
    expect(browser.service.checks.show, isNull);
  });
}
