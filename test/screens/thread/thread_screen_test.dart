import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/app/plugin_mocks.dart';
import '../../helpers/l10n/l10n.dart';
import '../../helpers/thread/thread_page.dart';

void main() {
  late List<MethodCall> tts;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    tts = mockTtsChannel();
  });

  for (final locale in translatedLocales) {
    testWidgets('shows the thread in ${locale.languageCode}', (tester) async {
      final strings = stringsFor(locale.languageCode);
      await pumpThread(tester, locale);

      expect(find.text(strings.threadTitle), findsOneWidget);
      expect(find.text(strings.threadAnswer), findsOneWidget);
      expect(find.text(strings.threadSources), findsOneWidget);
      expect(find.text(strings.threadFollowUpHint), findsOneWidget);
      expect(find.text('Answer'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('says in the app language when the thread cannot be saved', (
    tester,
  ) async {
    const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      pathProvider,
      (call) async => throw PlatformException(code: 'unavailable'),
    );
    addTearDown(() => messenger.setMockMethodCallHandler(pathProvider, null));
    await pumpThread(tester, const Locale('hi'));

    await tester.tap(find.byIcon(Iconsax.document_download));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('थ्रेड सहेजा नहीं जा सका'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('reads the answer in the app language', (tester) async {
    await pumpThread(tester, const Locale('es'));

    expect(
      tts.where((call) => call.method == 'setLanguage').map((c) => c.arguments),
      ['es-ES'],
    );
  });
}
