import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/library/empty_state.dart';

import '../../helpers/home/fake_home_screen.dart';
import '../../helpers/l10n/l10n.dart';

void main() {
  testWidgets('explains that the library is empty', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: EmptyState())),
    );

    expect(find.text('Your library is empty'), findsOneWidget);
    expect(
      find.text('Search history and saved arguments will appear here'),
      findsOneWidget,
    );
    expect(find.text('Start Searching'), findsOneWidget);
  });

  testWidgets('Start Searching switches the home screen to the Search tab', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: FakeHomeScreen(child: Scaffold(body: EmptyState())),
      ),
    );

    await tester.tap(find.text('Start Searching'));

    final home = tester.state<FakeHomeScreenState>(find.byType(FakeHomeScreen));
    expect(home.requestedTabs, [0]);
  });

  testWidgets('Start Searching does nothing outside the home screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: EmptyState())),
    );

    await tester.tap(find.text('Start Searching'));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Your library is empty'), findsOneWidget);
  });

  testWidgets('explains the empty library in Hindi', (tester) async {
    await tester.pumpWidget(
      localizedApp(
        locale: const Locale('hi'),
        home: const Scaffold(body: EmptyState()),
      ),
    );

    expect(find.text('आपकी लाइब्रेरी खाली है'), findsOneWidget);
    expect(find.text('खोजना शुरू करें'), findsOneWidget);
  });
}
