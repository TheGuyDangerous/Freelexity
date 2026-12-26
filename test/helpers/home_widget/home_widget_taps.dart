import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class HomeWidgetTaps {
  static const EventChannel _channel = EventChannel('home_widget/updates');

  MockStreamHandlerEventSink? _events;

  HomeWidgetTaps() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockStreamHandler(
      _channel,
      MockStreamHandler.inline(
        onListen: (_, events) {
          _events = events;
        },
        onCancel: (_) {
          _events = null;
        },
      ),
    );
    addTearDown(() => messenger.setMockStreamHandler(_channel, null));
  }

  void send(String uri) => _events!.success(uri);
}
