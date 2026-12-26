import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/models/model_manager_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/llm/model_manager_fakes.dart';
import '../../../helpers/llm/model_manager_setup.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ModelManagerSetup setup;
  late ModelManagerViewModel vm;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = ModelManagerSetup();
    vm = setup.createViewModel();
  });

  tearDown(() {
    vm.dispose();
    setup.deleteFiles();
  });

  test('a download goes on after the screen closes', () async {
    final model = fakeCuratedModel();
    setup.server.body = StreamController<List<int>>();
    final download = vm.download(model);
    setup.server.body!.add(fakeGgufBytes.sublist(0, 500));
    while (vm.downloadOf(model)?.receivedBytes != 500) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }

    vm.dispose();
    setup.server.body!.add(fakeGgufBytes.sublist(500));
    await setup.server.body!.close();
    await download;

    vm = setup.createViewModel();
    await vm.refresh();
    expect(vm.storedFor(model), isNotNull);
    expect(
      await savedModelFile(),
      model.fileName,
      reason: 'the first model is selected without the screen too',
    );
  });

  test('a screen opened again shows the download that is running', () async {
    final downloads = setup.createDownloads();
    final model = fakeCuratedModel();
    setup.server.body = StreamController<List<int>>();
    final first = setup.createViewModel(downloads: downloads);
    final download = first.download(model);
    setup.server.body!.add(fakeGgufBytes.sublist(0, 700));
    while (first.downloadOf(model)?.receivedBytes != 700) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    first.dispose();

    final again = setup.createViewModel(downloads: downloads);
    addTearDown(again.dispose);
    expect(again.downloadOf(model)?.receivedBytes, 700);

    again.cancelDownload(model);
    await download;
    expect(again.downloadOf(model), isNull);
    expect(await setup.store.partialBytes(model.fileName), 700);
    await setup.server.body!.close();
  });
}
