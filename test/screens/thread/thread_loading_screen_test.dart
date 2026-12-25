import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n.dart';
import '../../helpers/plugin_mocks.dart';

void main() {
  late List<MethodCall> toastCalls;

  setUp(() {
    // No API keys: the search stops before it reaches the network.
    SharedPreferences.setMockInitialValues({});
    toastCalls = mockToastChannel();
  });
  tearDown(() => L10n.current = L10n.fallback);

  List<Object?> toasts() => toastCalls
      .where((call) => call.method == 'showToast')
      .map((call) => (call.arguments as Map)['msg'])
      .toList();

  /// Opens the loading screen over a home page and shows its first frame.
  Future<void> open(WidgetTester tester, Locale locale,
      {String? savedThreadPath}) async {
    await tester.pumpWidget(localizedApp(
      locale: locale,
      home: const Text('home'),
    ));
    Navigator.of(tester.element(find.text('home')))
        .push(MaterialPageRoute<void>(
      builder: (_) => ThreadLoadingScreen(
        query: 'jaguar',
        savedThreadPath: savedThreadPath,
      ),
    ));
    // The new route is offstage for its first frame.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  /// Lets the screen finish and the toast's timer run out.
  Future<void> finish(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
  }

  for (final locale in translatedLocales) {
    testWidgets('says it is searching in ${locale.languageCode}',
        (tester) async {
      final strings = stringsFor(locale.languageCode);
      // As the first page, so its title is on screen from the first frame.
      await tester.pumpWidget(localizedApp(
        locale: locale,
        home: const ThreadLoadingScreen(query: 'jaguar'),
      ));

      expect(find.text(strings.threadSearching), findsOneWidget);
      expect(find.text('Searching...'), findsNothing);
      await finish(tester);
    });
  }

  testWidgets('without API keys it says why in the app language and closes',
      (tester) async {
    await open(tester, const Locale('es'));
    await finish(tester);

    expect(find.text('home'), findsOneWidget);
    expect(toasts(), [stringsFor('es').searchMissingApiKey('Brave Search')]);
  });

  testWidgets('names a saved thread while it opens', (tester) async {
    await open(tester, const Locale('fr'), savedThreadPath: '/missing.json');

    expect(find.text('Ouverture du fil enregistré'), findsOneWidget);
    // Looking for the file is real I/O, which fake time never finishes.
    await tester.pumpWidget(const SizedBox());
  });
}
