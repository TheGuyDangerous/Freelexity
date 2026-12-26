import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/quick_actions/home_widget_look.dart';
import 'package:freelexity/services/quick_actions/home_widget_sync.dart';

import '../../helpers/home_widget/home_widget_theme.dart';
import '../../helpers/l10n/l10n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('home_widget');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<MethodCall> calls;
  setUp(() {
    calls = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return true;
    });
  });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('saves the look and redraws both widgets', () async {
    final look = HomeWidgetLook.from(theme(Brightness.dark), stringsFor('fr'));

    await HomeWidgetSync().apply(look);

    final saved = {
      for (final call in calls.where((c) => c.method == 'saveWidgetData'))
        (call.arguments as Map)['id']: (call.arguments as Map)['data'],
    };
    expect(saved, look.toWidgetData());
    expect(
      calls
          .where((c) => c.method == 'updateWidget')
          .map((c) => (c.arguments as Map)['qualifiedAndroidName']),
      HomeWidgetSync.androidProviders,
    );
    expect(
      calls.last.method,
      'updateWidget',
      reason: 'the widgets redraw after everything is saved',
    );
  });

  test('does nothing for the look it applied last', () async {
    final sync = HomeWidgetSync();
    final look = HomeWidgetLook.from(theme(Brightness.dark), stringsFor('en'));

    await sync.apply(look);
    calls.clear();
    await sync.apply(
      HomeWidgetLook.from(theme(Brightness.dark), stringsFor('en')),
    );

    expect(calls, isEmpty);
  });

  test('tries again after a failure', () async {
    final sync = HomeWidgetSync();
    final look = HomeWidgetLook.from(theme(Brightness.dark), stringsFor('en'));
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => throw PlatformException(code: 'error'),
    );

    await sync.apply(look);
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return true;
    });
    await sync.apply(look);

    expect(calls, isNotEmpty);
  });

  test('is quiet where there are no widgets', () async {
    messenger.setMockMethodCallHandler(channel, null);

    await HomeWidgetSync().apply(
      HomeWidgetLook.from(theme(Brightness.dark), stringsFor('en')),
    );
  });
}
