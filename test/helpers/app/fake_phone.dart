import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/app/my_app.dart';
import 'package:freelexity/l10n/locale_provider.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../home_widget/home_widget_taps.dart';
import '../llm/chosen_model.dart';
import '../voice_input/fake_speech_channel.dart';
import 'plugin_mocks.dart';
import 'silent_network.dart';

class FakePhone {
  final WidgetTester tester;
  final FakeSpeechChannel _speech = FakeSpeechChannel();
  double _keyboard = 0;
  Size _screen = Size.zero;

  FakePhone(this.tester, {Map<String, Object> settings = const {}}) {
    SharedPreferences.setMockInitialValues({
      'first_launch': false,
      'braveApiKey': 'test-key',
      ...chosenModel,
      ...settings,
    });
    useSilentNetwork();
    mockTtsChannel();
    mockToastChannel();
    mockChannel('home_widget', (_) => null);
    HomeWidgetTaps();
  }

  bool get micOn => _speech.micOn;
  set micAllowed(bool allowed) => _speech.micAllowed = allowed;
  bool get keyboardOpen => tester.testTextInput.isVisible;

  Future<void> hear(
    String words, {
    List<String>? phrases,
    bool isFinal = false,
  }) async {
    _speech.hear(words, phrases, isFinal);
    await tester.pump();
  }

  Future<void> openApp({
    Size screen = const Size(430, 932),
    double keyboard = 336,
  }) async {
    _keyboard = keyboard;
    _screen = screen;
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = screen;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1500));
    await settle();
  }

  Future<void> settle() async {
    await tester.pump(const Duration(milliseconds: 300));
    tester.view.viewInsets = FakeViewPadding(
      bottom: keyboardOpen ? _keyboard : 0,
    );
    for (var i = 0; i < 7; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  bool isInView(Finder finder) =>
      tester.getRect(finder).bottom <=
      _screen.height - tester.view.viewInsets.bottom;

  Future<void> openKeyboard(Finder field) async {
    await tester.tap(field);
    await settle();
    expect(keyboardOpen, isTrue);
    expect(tester.view.viewInsets.bottom, _keyboard);
  }

  Future<void> closeApp() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 4));
  }
}
