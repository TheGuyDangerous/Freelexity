import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/locale_provider.dart';
import 'package:freelexity/main.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The parts of a phone that the search screen talks to, faked at their
/// platform channels: the microphone, the speech recogniser and the on-screen
/// keyboard. The network never answers, so a started search stays on screen.
class FakePhone {
  FakePhone(this.tester, {Map<String, Object> settings = const {}}) {
    SharedPreferences.setMockInitialValues({
      'first_launch': false,
      'braveApiKey': 'test-key',
      ...settings,
    });
    final overrides = HttpOverrides.current;
    HttpOverrides.global = _SilentNetwork();
    addTearDown(() => HttpOverrides.global = overrides);
    _mock(_speech, _onSpeechCall);
    _mock(_recorder, _onRecorderCall);
    _mock(const MethodChannel('flutter_tts'), (_) => 1);
    _mock(const MethodChannel('home_widget'), (_) => null);
    _mock(const MethodChannel('PonnamKarthik/fluttertoast'), (_) => true);
    _messenger.setMockStreamHandler(
      const EventChannel('home_widget/updates'),
      MockStreamHandler.inline(onListen: (_, _) {}),
    );
  }

  static const _speech = MethodChannel('plugin.csdcorp.com/speech_to_text');
  static const _recorder = MethodChannel('com.llfbandit.record/messages');

  final WidgetTester tester;

  /// Whether anything is using the microphone.
  bool micOn = false;
  bool micAllowed = true;
  double _keyboard = 0;
  Size _screen = Size.zero;

  TestDefaultBinaryMessenger get _messenger =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  void _mock(MethodChannel channel, Object? Function(MethodCall) answer) {
    _messenger.setMockMethodCallHandler(channel, (call) async => answer(call));
    addTearDown(() => _messenger.setMockMethodCallHandler(channel, null));
  }

  Object? _onSpeechCall(MethodCall call) {
    switch (call.method) {
      case 'initialize' || 'has_permission':
        return micAllowed;
      case 'listen':
        micOn = true;
        _report('notifyStatus', 'listening');
        return true;
      case 'stop' || 'cancel':
        if (!micOn) return false;
        micOn = false;
        _report('notifyStatus', 'notListening');
        _report('notifyStatus', 'done');
        return true;
    }
    return null;
  }

  Object? _onRecorderCall(MethodCall call) =>
      call.method == 'hasPermission' ? micAllowed : null;

  void _report(String method, String argument) {
    _messenger.handlePlatformMessage(
      _speech.name,
      _speech.codec.encodeMethodCall(MethodCall(method, argument)),
      (_) {},
    );
  }

  /// The recogniser understands [words]. After a pause iOS starts over with
  /// only the newest words, and the plugin adds all [phrases] so far.
  Future<void> hear(
    String words, {
    List<String>? phrases,
    bool isFinal = false,
  }) async {
    _report(
      'textRecognition',
      jsonEncode({
        'alternates': [
          {
            'recognizedWords': words,
            'recognizedPhrases': phrases,
            'confidence': 0.9,
          },
        ],
        'resultType': isFinal ? 2 : 0,
      }),
    );
    await tester.pump();
  }

  /// Opens the app on its home screen, on a phone of [screen] logical pixels
  /// whose keyboard is [keyboard] high.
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

  /// Lets a second pass and moves the keyboard to where the app wants it. The
  /// suggestions scroll forever, so `pumpAndSettle` would never return.
  Future<void> settle() async {
    await tester.pump(const Duration(milliseconds: 300));
    tester.view.viewInsets = FakeViewPadding(
      bottom: tester.testTextInput.isVisible ? _keyboard : 0,
    );
    for (var i = 0; i < 7; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  bool get keyboardOpen => tester.testTextInput.isVisible;

  /// Whether the keyboard leaves the whole of [finder] visible.
  bool isInView(Finder finder) =>
      tester.getRect(finder).bottom <=
      _screen.height - tester.view.viewInsets.bottom;

  Future<void> openKeyboard(Finder field) async {
    await tester.tap(field);
    await settle();
    expect(keyboardOpen, isTrue);
    expect(tester.view.viewInsets.bottom, _keyboard);
  }

  /// Unmounts the app and lets its timers run out.
  Future<void> closeApp() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 2));
  }
}

class _SilentNetwork extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _SilentClient();
}

class _SilentClient extends Fake implements HttpClient {
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) =>
      Completer<HttpClientRequest>().future;

  @override
  void close({bool force = false}) {}
}
