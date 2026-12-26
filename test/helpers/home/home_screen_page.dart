import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/home/home_screen.dart';
import 'package:home_widget/home_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../home_widget/home_widget_taps.dart';
import '../app/plugin_mocks.dart';

class HomeScreenPage {
  final WidgetTester tester;
  final HomeWidgetTaps _taps = HomeWidgetTaps();
  late final List<MethodCall> _speech;

  HomeScreenPage(this.tester, {String? launchedWith}) {
    SharedPreferences.setMockInitialValues({});
    HomeWidget.debugResetLaunches();
    mockTtsChannel();
    mockChannel('com.llfbandit.record/messages', (_) => null);
    mockChannel('home_widget', (call) {
      final isLaunch = call.method == 'initiallyLaunchedFromHomeWidget';
      return isLaunch ? launchedWith : null;
    });
    _speech = mockChannel('plugin.csdcorp.com/speech_to_text', (call) {
      final isStart = call.method == 'initialize' || call.method == 'listen';
      return isStart ? true : null;
    });
  }

  List<String> get speechCalls => [for (final call in _speech) call.method];

  FocusNode get searchFocus =>
      tester.widget<TextField>(find.byType(TextField)).focusNode!;

  Future<void> open([
    Widget app = const MaterialApp(home: HomeScreen()),
  ]) async {
    await tester.pumpWidget(app);
    await pumpFrames();
  }

  Future<void> pumpFrames() async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> tapWidget(String uri) async {
    await tester.runAsync(() async {
      _taps.send(uri);
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    await pumpFrames();
  }

  Future<void> close() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }
}
