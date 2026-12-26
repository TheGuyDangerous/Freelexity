import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thread/fake_url_launcher.dart';
import '../../../helpers/thread/sources_page.dart';

void main() {
  late FakeUrlLauncher launcher;

  setUp(() => launcher = useFakeUrlLauncher());

  testWidgets('shows a source\'s details with tidied text in a bottom sheet', (
    tester,
  ) async {
    await tester.pumpWidget(sources(results));
    await openSource(tester, 'en.wikipedia.org');

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(inSheet('Jaguar facts'), findsOneWidget);
    expect(inSheet('The jaguar is a large cat.'), findsOneWidget);
    expect(inSheet('en.wikipedia.org'), findsOneWidget);
    expect(find.text('Visit Website'), findsOneWidget);
  });

  testWidgets('opens the source in the browser from the details sheet', (
    tester,
  ) async {
    await tester.pumpWidget(sources(results));
    await openSource(tester, 'www.jaguar.com');

    await tester.tap(find.text('Visit Website'));
    await tester.pump();

    expect(launcher.checked, ['https://www.jaguar.com/models']);
    expect(launcher.launched, ['https://www.jaguar.com/models']);
  });

  testWidgets('does not try to open a URL no app can handle', (tester) async {
    launcher.canLaunchResult = false;
    await tester.pumpWidget(sources(results));
    await openSource(tester, 'www.jaguar.com');

    await tester.tap(find.text('Visit Website'));
    await tester.pump();

    expect(launcher.checked, hasLength(1));
    expect(launcher.launched, isEmpty);
  });

  testWidgets('uses "No Title" for a source without a title', (tester) async {
    await tester.pumpWidget(
      sources([
        {'url': 'https://example.com/page'},
      ]),
    );
    await openSource(tester, 'example.com');

    expect(find.text('No Title'), findsOneWidget);
  });
}
