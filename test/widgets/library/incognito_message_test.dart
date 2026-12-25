import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/library/incognito_message.dart';

import '../../helpers/fake_home_screen.dart';

void main() {
  testWidgets('explains that history is not kept in incognito mode', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: IncognitoMessage())));

    expect(find.text('Incognito Mode Active'), findsOneWidget);
    expect(find.text('Your search history is not being saved in this mode'), findsOneWidget);
    expect(
      find.text('To view your search history, turn off incognito mode in settings'),
      findsOneWidget,
    );
  });

  testWidgets('Go to Settings switches the home screen to the Settings tab', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: FakeHomeScreen(child: Scaffold(body: IncognitoMessage())),
    ));

    await tester.tap(find.text('Go to Settings'));

    final home = tester.state<FakeHomeScreenState>(find.byType(FakeHomeScreen));
    expect(home.requestedTabs, [2]);
  });

  testWidgets('Go to Settings does nothing outside the home screen', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: IncognitoMessage())));

    await tester.tap(find.text('Go to Settings'));
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}
