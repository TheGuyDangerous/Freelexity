import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/utils/share_helper.dart';

import '../helpers/app/plugin_mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('dev.fluttercommunity.plus/share');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<MethodCall> toasts;

  setUp(() => toasts = mockToastChannel());
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  Future<void> share() => shareText(
    'Try it',
    origin: const Rect.fromLTWH(300, 60, 48, 40),
    copiedMessage: 'Copied',
  );

  test('opens the share sheet at the button', () async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return '';
    });

    await share();

    final arguments = calls.single.arguments as Map;
    expect(arguments['text'], 'Try it');
    expect(arguments['originX'], 300);
    expect(arguments['originY'], 60);
    expect(toasts, isEmpty);
  });

  test('copies the text when there is no share sheet', () async {
    final copied = <Object?>[];
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => throw PlatformException(code: 'unavailable'),
    );
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      copied.add(call.arguments);
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await share();

    expect(copied, [
      {'text': 'Try it'},
    ]);
    expect((toasts.single.arguments as Map)['msg'], 'Copied');
  });
}
