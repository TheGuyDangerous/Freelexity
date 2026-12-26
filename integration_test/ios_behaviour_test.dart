// What only a real iOS app can show: its own audio channel, the speech plugins
// behind it, and the share sheet's anchor. Run it on a fresh install.
//
//   flutter test integration_test/ios_behaviour_test.dart -d <iOS simulator>
//
// With --dart-define=PAUSE_SECONDS=3 it waits at every step that prints
// "SHOW", long enough to take a screenshot.
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:freelexity/main.dart' as app;
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:freelexity/services/search_service.dart';
import 'package:freelexity/utils/audio_helpers.dart';
import 'package:iconsax/iconsax.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Zero unless PAUSE_SECONDS is set, which the analyzer cannot know.
// ignore: use_named_constants
const _pause = Duration(seconds: int.fromEnvironment('PAUSE_SECONDS'));

/// Answers every search at once, without the network.
class _InstantSearch extends Fake implements SearchService {
  @override
  Future<List<Map<String, dynamic>>> getBasicSearchResults(
    String query,
  ) async => [];

  @override
  Future<Map<String, dynamic>?> performSearch(
    BuildContext context,
    String query, {
    ValueChanged<SearchStage>? onStage,
  }) async => {
    'query': query,
    'summary': 'The jaguar is a large cat. ' * 20,
    'searchResults': [
      {
        'title': 'Jaguar, the largest cat of the Americas and its habitat',
        'url': 'https://example.com/jaguar',
        'scrapedContent': 'The jaguar is a large cat species. ' * 20,
      },
    ],
  };
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // The simulator turns accessibility on shortly after the start. When that
  // happens during the test, the framework takes it for a leak of the test.
  setUpAll(() async {
    for (var i = 0; i < 100 && !binding.semanticsEnabled; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  });

  /// The suggestions never stop scrolling, so `pumpAndSettle` would not
  /// return.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> show(WidgetTester tester, String name) async {
    debugPrint('SHOW $name');
    final end = DateTime.now().add(_pause);
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('reading aloud and giving the sound back works', (tester) async {
    final tts = FlutterTts();
    final done = <String>[];
    tts.setCompletionHandler(() => done.add('read'));
    await speakAloud(tts, 'Hello');
    for (var i = 0; i < 200 && done.isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(done, ['read']);

    // Throws when the app has no such channel or iOS refuses.
    await const MethodChannel('freelexity/audio_session')
        .invokeMethod<void>('release');
  });

  testWidgets('a search can always be left', (tester) async {
    SharedPreferences.setMockInitialValues({'first_launch': false});
    app.main();
    final field = find.byType(TextField);
    for (var i = 0; i < 100 && field.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    // Without API keys the search fails. The home screen must survive that.
    await tester.enterText(field, 'jaguar');
    await tester.pump();
    await tester.tap(find.byIcon(Iconsax.send_1));
    await settle(tester);
    expect(find.byType(ThreadLoadingScreen), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
    await show(tester, 'home after a failed search');

    unawaited(
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .push(
            MaterialPageRoute<void>(
              builder: (_) => ThreadLoadingScreen(
                query: 'jaguar',
                searchService: _InstantSearch(),
              ),
            ),
          ),
    );
    await settle(tester);
    expect(find.byType(ThreadScreen), findsOneWidget);
    await tester.tap(find.text('Sources'));
    await settle(tester);
    await tester.tap(find.text('example.com'));
    await settle(tester);
    expect(find.text('Visit Website').hitTestable(), findsOneWidget);
    await show(tester, 'source sheet');
    await tester.tapAt(const Offset(200, 100));
    await settle(tester);

    await tester.dragFrom(const Offset(5, 400), const Offset(300, 0));
    await settle(tester);
    expect(find.byType(ThreadScreen), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
    await show(tester, 'home after a swipe back');
  });
}
