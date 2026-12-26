// HomeScreen and SearchScreen with home screen widget launches, end to end
// on the Dart side: home_widget, speech_to_text, flutter_tts and record are
// faked at their platform channels.
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/home/home_screen.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n.dart';

const _homeWidget = MethodChannel('home_widget');
const _homeWidgetTaps = EventChannel('home_widget/updates');
const _speech = MethodChannel('plugin.csdcorp.com/speech_to_text');
const _tts = MethodChannel('flutter_tts');
const _record = MethodChannel('com.llfbandit.record/messages');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<String> speechCalls;
  late MockStreamHandlerEventSink? taps;

  TestDefaultBinaryMessenger messenger() =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  void launchedWith(String? uri) {
    messenger().setMockMethodCallHandler(_homeWidget, (call) async {
      return call.method == 'initiallyLaunchedFromHomeWidget' ? uri : null;
    });
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    HomeWidget.debugResetLaunches();
    speechCalls = [];
    taps = null;
    launchedWith(null);
    messenger().setMockStreamHandler(
      _homeWidgetTaps,
      MockStreamHandler.inline(
        onListen: (_, events) {
          taps = events;
        },
        onCancel: (_) {
          taps = null;
        },
      ),
    );
    messenger().setMockMethodCallHandler(_speech, (call) async {
      speechCalls.add(call.method);
      return call.method == 'initialize' || call.method == 'listen'
          ? true
          : null;
    });
    messenger().setMockMethodCallHandler(_tts, (_) async => 1);
    messenger().setMockMethodCallHandler(_record, (_) async => null);
  });

  tearDown(() {
    for (final channel in [_homeWidget, _speech, _tts, _record]) {
      messenger().setMockMethodCallHandler(channel, null);
    }
    messenger().setMockStreamHandler(_homeWidgetTaps, null);
  });

  /// The search field of the search tab.
  FocusNode searchFocus(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).focusNode!;

  Future<void> pumpFrames(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// Unmounts the screens so their timers stop before the test ends.
  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('a launch from the search bar widget focuses the search field', (
    tester,
  ) async {
    launchedWith('freelexity://search?focus=1');

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await pumpFrames(tester);

    expect(searchFocus(tester).hasFocus, isTrue);
    await unmount(tester);
  });

  testWidgets('a normal launch leaves the search field alone', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await pumpFrames(tester);

    expect(searchFocus(tester).hasFocus, isFalse);
    expect(speechCalls, isNot(contains('listen')));
    await unmount(tester);
  });

  testWidgets('a launch from the voice button starts listening', (
    tester,
  ) async {
    launchedWith('freelexity://voice');

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await pumpFrames(tester);

    expect(speechCalls, contains('listen'));
    await unmount(tester);
  });

  testWidgets(
    'a widget tap on another tab goes back to search and focuses it',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
      await pumpFrames(tester);
      await tester.tap(find.text('Library'));
      await pumpFrames(tester);
      expect(find.byType(TextField), findsNothing);

      // The faked event channel delivers outside the test's fake clock.
      await tester.runAsync(() async {
        taps!.success('freelexity://search?focus=1');
        await Future<void>.delayed(const Duration(milliseconds: 20));
      });
      await pumpFrames(tester);

      expect(searchFocus(tester).hasFocus, isTrue);
      await unmount(tester);
    },
  );

  for (final locale in translatedLocales) {
    testWidgets('the navigation bar is in ${locale.languageCode}', (
      tester,
    ) async {
      final strings = stringsFor(locale.languageCode);
      Finder tab(String label) => find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      );

      await tester.pumpWidget(
        localizedApp(locale: locale, home: const HomeScreen()),
      );
      await pumpFrames(tester);

      expect(tab(strings.navSearch), findsOneWidget);
      expect(tab(strings.navLibrary), findsOneWidget);
      expect(tab(strings.navSettings), findsOneWidget);
      expect(tab('Library'), findsNothing);

      // The translated tabs still switch screens.
      await tester.tap(tab(strings.navLibrary));
      await pumpFrames(tester);
      expect(find.byType(TextField), findsNothing);
      await unmount(tester);
    });
  }
}
