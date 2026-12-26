import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/utils/clipboard_helper.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app/plugin_mocks.dart';
import '../helpers/l10n/l10n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<MethodCall> toasts;
  late List<Object?> clipboard;

  setUp(() {
    toasts = mockToastChannel();
    clipboard = [];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') clipboard.add(call.arguments);
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
  });

  group('copyToClipboard', () {
    test('puts the text on the clipboard', () async {
      await copyToClipboard('Jaguars can run at 80 km/h.');

      expect(clipboard, [
        {'text': 'Jaguars can run at 80 km/h.'},
      ]);
    });

    test('confirms with a short toast at the bottom', () async {
      await copyToClipboard('anything');

      expect(toasts, hasLength(1));
      expect(toasts.single.method, 'showToast');
      final args = toasts.single.arguments as Map<Object?, Object?>;
      expect(args['msg'], 'Copied to clipboard');
      expect(args['length'], 'short');
      expect(args['gravity'], 'bottom');
      expect(args['time'], 1);
      expect(args['fontSize'], 16.0);
      expect(args['bgcolor'], Colors.grey[800]!.toARGB32());
      expect(args['textcolor'], Colors.white.toARGB32());
    });

    test('shows a custom message when given one', () async {
      await copyToClipboard('https://example.com', message: 'Link copied');

      final args = toasts.single.arguments as Map<Object?, Object?>;
      expect(args['msg'], 'Link copied');
    });
  });

  test('confirms in the app language', () async {
    useLocale('es');

    await copyToClipboard('anything');

    final args = toasts.single.arguments as Map<Object?, Object?>;
    expect(args['msg'], 'Copiado al portapapeles');
  });
}
