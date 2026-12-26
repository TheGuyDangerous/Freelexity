import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/model_manager_screen.dart';
import 'package:freelexity/screens/settings/model_manager_view_model.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/on_device/gguf_file_picker.dart';
import 'package:freelexity/services/llm/on_device/model_catalog.dart';
import 'package:freelexity/services/llm/on_device/model_downloader.dart';
import 'package:freelexity/services/llm/on_device/model_downloads.dart';
import 'package:freelexity/services/llm/on_device/model_speed_store.dart';
import 'package:freelexity/services/llm/on_device/model_store.dart';
import 'package:freelexity/services/llm/on_device/on_device_model_host.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_local_llm_runtime.dart';
import '../../helpers/l10n.dart';
import '../../helpers/model_manager_fakes.dart';
import '../../helpers/pump.dart';

void main() {
  late Directory root;
  late Directory modelsDir;
  late FakeModelServer server;
  late FakeLocalLlmRuntime runtime;
  late OnDeviceModelHost host;
  late FakeGgufFilePicker picker;
  late ModelManagerViewModel vm;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    root = Directory.systemTemp.createTempSync('model_manager_screen_test');
    modelsDir = Directory(p.join(root.path, 'models'));
    final store = ModelStore(directory: () async => modelsDir);
    server = FakeModelServer();
    runtime = FakeLocalLlmRuntime();
    host = OnDeviceModelHost(createRuntime: () => runtime);
    picker = FakeGgufFilePicker();
    vm = ModelManagerViewModel(
      store: store,
      downloads: ModelDownloads(
        downloader: ModelDownloader(store: store, client: server.client),
      ),
      host: host,
      memory: fakeMemory(total: 4000000000, available: 1500000000),
      picker: picker,
    );
  });

  tearDown(() {
    vm.dispose();
    root.deleteSync(recursive: true);
  });

  Future<void> pumpScreen(WidgetTester tester, {Locale? locale}) async {
    tester.view.physicalSize = const Size(1000, 8000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      locale == null
          ? MaterialApp(home: ModelManagerScreen(viewModel: vm))
          : localizedApp(
              locale: locale,
              home: ModelManagerScreen(viewModel: vm),
            ),
    );
    await pumpUntil(tester, () => vm.isLoaded);
    await tester.pump();
  }

  CuratedModel catalog(String idPrefix) =>
      curatedModels.firstWhere((m) => m.id.startsWith(idPrefix));

  testWidgets('shows storage, RAM and every curated model', (tester) async {
    await pumpScreen(tester);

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
    await pumpScreen(tester);

    final phi = find.byKey(Key('curated-${catalog('phi-3.5').id}'));
    final llama3b = find.byKey(Key('curated-${catalog('llama-3.2-3b').id}'));
    final qwen = find.byKey(Key('curated-${catalog('qwen2.5-0.5b').id}'));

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

  testWidgets('shows download progress and can pause and resume', (
    tester,
  ) async {
    final qwen = catalog('qwen2.5-0.5b');
    server.body = StreamController<List<int>>();
    await pumpScreen(tester);

    await tester.tap(find.byKey(Key('download-${qwen.id}')));
    await pumpUntil(
      tester,
      () => find.byKey(Key('progress-${qwen.id}')).evaluate().isNotEmpty,
    );
    expect(find.textContaining('of 491 MB (0%)'), findsOneWidget);

    server.body!.add(fakeGgufBytes.sublist(0, 1200));
    final part = File(p.join(modelsDir.path, '${qwen.fileName}.part'));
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
    await tester.runAsync(() => server.body!.close());
  });

  testWidgets('imports, loads, unloads and deletes a custom model', (
    tester,
  ) async {
    final picked = File(p.join(root.path, 'custom.gguf'))
      ..writeAsBytesSync(fakeGgufBytes);
    picker.next = PickedFile(path: picked.path, isTemporaryCopy: false);
    await pumpScreen(tester);

    await tester.tap(find.byKey(const Key('import-model')));
    await pumpUntil(
      tester,
      () => find.byKey(const Key('imported-custom.gguf')).evaluate().isNotEmpty,
    );
    expect(
      find.byKey(const Key('in-use-custom.gguf')),
      findsOneWidget,
      reason: 'the first model is selected automatically',
    );
    expect(
      (await tester.runAsync(() => LlmSettingsStore().load()))!
          .onDeviceModelFile,
      'custom.gguf',
    );

    await tester.tap(find.byKey(const Key('load-custom.gguf')));
    await pumpUntil(tester, () => host.state == ModelLoadState.loaded);
    await tester.pump();
    expect(
      tester.widget<Text>(find.byKey(const Key('loaded-model'))).data,
      'custom.gguf',
    );

    await tester.tap(find.byKey(const Key('unload-custom.gguf')));
    await pumpUntil(tester, () => host.state == ModelLoadState.unloaded);

    await tester.tap(find.byKey(const Key('delete-custom.gguf')));
    await tester.pumpAndSettle();
    expect(find.text('Delete custom.gguf?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm-delete')));
    await pumpUntil(
      tester,
      () => find.byKey(const Key('imported-custom.gguf')).evaluate().isEmpty,
    );
    expect(File(p.join(modelsDir.path, 'custom.gguf')).existsSync(), isFalse);
  });

  testWidgets('shows how fast a model wrote on this phone', (tester) async {
    await tester.runAsync(() async {
      await modelsDir.create(recursive: true);
      await writeTempGguf(modelsDir, 'mine.gguf');
      await const ModelSpeedStore().record('mine.gguf', 6.34);
    });
    await pumpScreen(tester, locale: const Locale('fr'));

    expect(find.text(stringsFor('fr').modelsSpeed('6,3')), findsOneWidget);

    // A new reply on this phone replaces it as soon as it is written.
    runtime
      ..replyTokens = 90
      ..replyTime = const Duration(seconds: 10);
    await tester.runAsync(
      () => host.generate(
        modelPath: p.join(modelsDir.path, 'mine.gguf'),
        system: 's',
        user: 'u',
        maxTokens: 64,
      ),
    );
    await tester.pump();

    expect(find.text(stringsFor('fr').modelsSpeed('9,0')), findsOneWidget);
  });

  testWidgets('a curated model on disk can be put to use', (tester) async {
    final llama = catalog('llama-3.2-1b');
    modelsDir.createSync(recursive: true);
    File(p.join(modelsDir.path, llama.fileName))
        .writeAsBytesSync(fakeGgufBytes);
    await pumpScreen(tester);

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

  group('in other languages', () {
    for (final locale in translatedLocales) {
      testWidgets('fits a phone in ${locale.languageCode}', (tester) async {
        final strings = stringsFor(locale.languageCode);
        await pumpScreen(tester, locale: locale);
        // A 360 dp wide phone, tall enough for the whole list.
        tester.view.physicalSize = const Size(1080, 24000);
        tester.view.devicePixelRatio = 3;
        await tester.pump();

        expect(find.text(strings.modelsTitle), findsOneWidget);
        expect(find.text(strings.modelsDownloadHeading), findsOneWidget);
        expect(find.text(strings.modelsRecommended), findsOneWidget);
        expect(find.text(strings.modelDescriptionPhi), findsOneWidget);
        expect(find.text(strings.modelsNoneLoaded), findsOneWidget);
        expect(find.text('Download a model'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('translates the description of every curated model', (
      tester,
    ) async {
      await pumpScreen(tester, locale: const Locale('es'));

      for (final model in curatedModels) {
        final card = find.byKey(Key('curated-${model.id}'));
        expect(
          find.descendant(of: card, matching: find.text(model.description)),
          findsNothing,
          reason: '${model.id} has no translated description',
        );
      }
    });

    testWidgets('writes sizes and RAM the French way', (tester) async {
      await pumpScreen(tester, locale: const Locale('fr'));

      expect(
        tester.widget<Text>(find.byKey(const Key('storage-used'))).data,
        '0\u00A0o',
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('device-ram'))).data,
        '1,50\u00A0Go libres sur 4,00\u00A0Go',
      );
      expect(find.text('Télécharger 808\u00A0Mo'), findsOneWidget);
      final phi = find.byKey(Key('curated-${catalog('phi-3.5').id}'));
      expect(
        find.descendant(
          of: phi,
          matching: find.text(
            'Sans doute trop lourd pour ce téléphone (4,00\u00A0Go de RAM).',
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('shows download progress and the pause message in Spanish', (
      tester,
    ) async {
      final qwen = catalog('qwen2.5-0.5b');
      server.body = StreamController<List<int>>();
      await pumpScreen(tester, locale: const Locale('es'));

      await tester.tap(find.byKey(Key('download-${qwen.id}')));
      await pumpUntil(
        tester,
        () => find.byKey(Key('progress-${qwen.id}')).evaluate().isNotEmpty,
      );
      expect(find.textContaining('de 491 MB (0\u00A0%)'), findsOneWidget);
      expect(find.text('Cancelar'), findsOneWidget);

      server.body!.add(fakeGgufBytes.sublist(0, 1200));
      final part = File(p.join(modelsDir.path, '${qwen.fileName}.part'));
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
      await tester.runAsync(() => server.body!.close());
    });
  });
}
