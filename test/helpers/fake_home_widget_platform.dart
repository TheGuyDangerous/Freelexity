import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeHomeWidgetPlatform {
  FakeHomeWidgetPlatform({this.initialUri});

  String? initialUri;
  MockStreamHandlerEventSink? _taps;
  final _listening = Completer<void>();

  Future<void> get listening => _listening.future;

  void install() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(const MethodChannel('home_widget'), (
      call,
    ) async {
      if (call.method == 'initiallyLaunchedFromHomeWidget') return initialUri;
      return null;
    });
    messenger.setMockStreamHandler(
      const EventChannel('home_widget/updates'),
      MockStreamHandler.inline(
        onListen: (_, events) {
          _taps = events;
          if (!_listening.isCompleted) _listening.complete();
        },
        onCancel: (_) => _taps = null,
      ),
    );
  }

  void tap(String uri) => _taps!.success(uri);

  static void uninstall() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('home_widget'),
      null,
    );
    messenger.setMockStreamHandler(
      const EventChannel('home_widget/updates'),
      null,
    );
  }
}
