import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/settings/search/reset_google_tile.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/google/fake_google_browser.dart';
import '../../../helpers/l10n/l10n.dart';

void main() {
  late FakeGoogleBrowser browser;

  setUp(() => browser = FakeGoogleBrowser());

  Future<void> tapReset(WidgetTester tester) async {
    await tester.pumpWidget(
      localizedApp(
        home: Scaffold(body: ResetGoogleTile(browser: browser)),
      ),
    );
    await tester.tap(find.text('Reset Google data'));
    await tester.pump();
  }

  testWidgets('forgets what Google saved', (tester) async {
    await tapReset(tester);
    expect(browser.timesReset, 1);
    expect(find.text('Google data was reset'), findsOneWidget);
  });

  testWidgets('says when it did not work', (tester) async {
    browser.failure = StateError('no web view');
    await tapReset(tester);
    expect(find.text('Could not reset the Google data'), findsOneWidget);
  });
}
