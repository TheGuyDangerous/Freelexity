import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/models/model_manager_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/pump.dart';
import '../../../helpers/llm/model_manager_fakes.dart';
import '../../../helpers/llm/model_manager_page.dart';
import '../../../helpers/llm/model_manager_setup.dart';

void main() {
  late ModelManagerSetup setup;
  late ModelManagerController controller;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = ModelManagerSetup();
    controller = setup.createController(
      totalRam: 4000000000,
      freeRam: 1500000000,
    );
  });

  tearDown(() {
    controller.dispose();
    setup.deleteFiles();
  });

  testWidgets('shows download progress and can pause and resume', (
    tester,
  ) async {
    final qwen = catalogModel('qwen2.5-0.5b');
    setup.server.body = StreamController<List<int>>();
    await showModelManager(tester, controller);

    await tester.tap(find.byKey(Key('download-${qwen.id}')));
    await pumpUntil(
      tester,
      () => find.byKey(Key('progress-${qwen.id}')).evaluate().isNotEmpty,
    );
    expect(find.textContaining('of 491 MB (0%)'), findsOneWidget);

    setup.server.body!.add(fakeGgufBytes.sublist(0, 1200));
    final part = File(p.join(setup.modelsDir.path, '${qwen.fileName}.part'));
    await pumpUntil(
      tester,
      () => part.existsSync() && part.lengthSync() == 1200,
    );
    await tester.tap(find.byKey(Key('cancel-${qwen.id}')));
    await pumpUntil(
      tester,
      () => find.text('Resume (0%)').evaluate().isNotEmpty,
    );

    expect(
      find.text('Download paused. Tap Resume to continue.'),
      findsOneWidget,
    );
    expect(find.byKey(Key('progress-${qwen.id}')), findsNothing);
    await tester.runAsync(() => setup.server.body!.close());
  });

  testWidgets('shows download progress and the pause message in Spanish', (
    tester,
  ) async {
    final qwen = catalogModel('qwen2.5-0.5b');
    setup.server.body = StreamController<List<int>>();
    await showModelManager(tester, controller, locale: const Locale('es'));

    await tester.tap(find.byKey(Key('download-${qwen.id}')));
    await pumpUntil(
      tester,
      () => find.byKey(Key('progress-${qwen.id}')).evaluate().isNotEmpty,
    );
    expect(find.textContaining('de 491 MB (0\u00A0%)'), findsOneWidget);
    expect(find.text('Cancelar'), findsOneWidget);

    setup.server.body!.add(fakeGgufBytes.sublist(0, 1200));
    final part = File(p.join(setup.modelsDir.path, '${qwen.fileName}.part'));
    await pumpUntil(
      tester,
      () => part.existsSync() && part.lengthSync() == 1200,
    );
    await tester.tap(find.byKey(Key('cancel-${qwen.id}')));
    await pumpUntil(
      tester,
      () => find.text('Reanudar (0\u00A0%)').evaluate().isNotEmpty,
    );

    expect(
      find.text('Descarga en pausa. Toca Reanudar para continuar.'),
      findsOneWidget,
    );
    await tester.runAsync(() => setup.server.body!.close());
  });
}
