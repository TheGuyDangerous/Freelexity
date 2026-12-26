import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/models/model_manager_view_model.dart';
import 'package:freelexity/services/llm/on_device/catalog/model_catalog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/llm/model_manager_fakes.dart';
import '../../../helpers/llm/model_manager_page.dart';
import '../../../helpers/llm/model_manager_setup.dart';
import '../../../helpers/app/pump.dart';

void main() {
  late ModelManagerSetup setup;
  late ModelManagerViewModel vm;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = ModelManagerSetup();
    vm = setup.createViewModel(totalRam: 4000000000, freeRam: 1500000000);
  });

  tearDown(() {
    vm.dispose();
    setup.deleteFiles();
  });

  testWidgets('shows storage, RAM and every curated model', (tester) async {
    await showModelManager(tester, vm);

    expect(
      tester.widget<Text>(find.byKey(const Key('storage-used'))).data,
      '0 B',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('device-ram'))).data,
      '1.50 GB free of 4.00 GB',
    );
    expect(find.textContaining('None. A model loads'), findsOneWidget);
    for (final model in curatedModels) {
      expect(find.text(model.name), findsOneWidget);
      expect(find.byKey(Key('download-${model.id}')), findsOneWidget);
    }
    expect(find.text('Recommended'), findsOneWidget);
    expect(find.text('Download 808 MB'), findsOneWidget);
  });

  testWidgets('warns about models that do not fit in RAM', (tester) async {
    await showModelManager(tester, vm);

    final phi = find.byKey(Key('curated-${catalogModel('phi-3.5').id}'));
    final llama3b = find.byKey(
      Key('curated-${catalogModel('llama-3.2-3b').id}'),
    );
    final qwen = find.byKey(Key('curated-${catalogModel('qwen2.5-0.5b').id}'));

    expect(
      find.descendant(
        of: phi,
        matching: find.textContaining('Probably too large'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: llama3b,
        matching: find.textContaining('of RAM is free now'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: qwen, matching: find.textContaining('RAM is free')),
      findsNothing,
    );
  });

  testWidgets('a curated model on disk can be put to use', (tester) async {
    final llama = catalogModel('llama-3.2-1b');
    setup.modelsDir.createSync(recursive: true);
    File(p.join(setup.modelsDir.path, llama.fileName))
        .writeAsBytesSync(fakeGgufBytes);
    await showModelManager(tester, vm);

    expect(find.byKey(Key('download-${llama.id}')), findsNothing);
    await tester.tap(find.byKey(Key('use-${llama.fileName}')));
    await pumpUntil(
      tester,
      () => find.byKey(Key('in-use-${llama.fileName}')).evaluate().isNotEmpty,
    );

    expect(
      find.text('${llama.name} will summarize your searches.'),
      findsOneWidget,
    );
  });
}
