import 'package:background_downloader/background_downloader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/models/model_manager_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/pump.dart';
import '../../../helpers/llm/empty_part.dart';
import '../../../helpers/llm/model_manager_page.dart';
import '../../../helpers/llm/model_manager_setup.dart';

void main() {
  final qwen = catalogModel('qwen2.5-0.5b');
  late ModelManagerSetup setup;
  late ModelManagerController controller;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = ModelManagerSetup();
    controller = setup.createController();
  });

  tearDown(() {
    controller.dispose();
    setup.deleteFiles();
  });

  testWidgets('pauses, resumes and cancels a download', (tester) async {
    await showModelManager(tester, controller);
    await tapAndSettle(tester, find.byKey(Key('download-${qwen.id}')));
    expect(find.textContaining('of 491 MB (0%)'), findsOneWidget);

    setup.fakes.progress(qwen, 0.25);
    await tester.pump();
    expect(find.text('123 MB of 491 MB (25%)'), findsOneWidget);

    await tapAndSettle(tester, find.byKey(Key('pause-${qwen.id}')));
    await setup.fakes.report(qwen, TaskStatus.paused);
    await tester.pump();
    expect(find.text('Paused at 25%'), findsOneWidget);

    await tapAndSettle(tester, find.text('Resume'));
    await setup.fakes.report(qwen, TaskStatus.running);
    await tester.pump();
    expect(find.text('123 MB of 491 MB (25%)'), findsOneWidget);

    await tester.tap(find.byKey(Key('cancel-${qwen.id}')));
    final download = find.byKey(Key('download-${qwen.id}'));
    await pumpUntil(tester, () => download.evaluate().isNotEmpty);
    expect(setup.fakes.downloader.calls, [
      'enqueue ${qwen.id} on Wi-Fi',
      'pause ${qwen.id}',
      'resume ${qwen.id} on Wi-Fi',
      'cancel ${qwen.id}',
    ]);
  });

  testWidgets('offers to go on after a failure', (tester) async {
    await showModelManager(tester, controller, locale: const Locale('es'));
    await tapAndSettle(tester, find.byKey(Key('download-${qwen.id}')));
    await tester.runAsync(() async {
      final parts = await setup.store.partsOf(qwen);
      for (var i = 0; i < 16; i++) {
        writeEmptyPart(parts, i);
      }
      await setup.fakes.report(qwen, TaskStatus.failed);
    });
    await tapAndSettle(tester, find.byType(Scaffold));

    expect(find.textContaining('La descarga se interrumpió.'), findsOneWidget);
    expect(find.text('Reanudar (52\u00A0%)'), findsOneWidget);
  });

  testWidgets('a page opened later shows what happened', (tester) async {
    await tester.runAsync(
      () => setup.fakes.report(
        qwen,
        TaskStatus.failed,
        TaskHttpException('', 503),
      ),
    );

    await showModelManager(tester, controller);

    expect(find.textContaining('HTTP 503'), findsOneWidget);
  });
}
