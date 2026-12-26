import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/app/pump.dart';
import '../../../helpers/app/themed_app.dart';
import '../../../helpers/app/toast_texts.dart';
import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/library/thread_file.dart';
import '../../../helpers/thread/loading_screen_page.dart';

void main() {
  late List<MethodCall> toastCalls;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    toastCalls = mockToastChannel();
  });

  testWidgets('searches again when its file is not a JSON object', (
    tester,
  ) async {
    final path = threadFile('["no", "object"]');
    await tester.pumpWidget(
      themedApp(ThreadLoadingScreen(query: 'jaguar', savedThreadPath: path)),
    );

    await pumpUntil(tester, () => toastTexts(toastCalls).isNotEmpty);
    await finishLoading(tester);

    expect(find.byType(ThreadScreen), findsNothing);
    expect(toastTexts(toastCalls), [
      stringsFor('en').searchMissingApiKey('Brave Search'),
    ]);
  });

  testWidgets('does not search when it was closed while its file loads', (
    tester,
  ) async {
    final path = threadFile('"broken"');
    await tester.pumpWidget(
      themedApp(ThreadLoadingScreen(query: 'jaguar', savedThreadPath: path)),
    );
    await tester.pumpWidget(const SizedBox());
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }

    expect(toastTexts(toastCalls), isEmpty);
  });
}
