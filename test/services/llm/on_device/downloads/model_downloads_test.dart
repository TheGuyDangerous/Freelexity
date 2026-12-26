import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/on_device/downloads/model_downloader.dart';
import 'package:freelexity/services/llm/on_device/downloads/model_downloads.dart';
import 'package:freelexity/services/llm/on_device/storage/model_store.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/llm/model_manager_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late ModelStore store;
  late FakeModelServer server;
  late ModelDownloads downloads;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    root = await Directory.systemTemp.createTemp('model_downloads_test');
    store = ModelStore(
      directory: () async => Directory(p.join(root.path, 'm')),
    );
    server = FakeModelServer();
    downloads = ModelDownloads(
      downloader: ModelDownloader(store: store, client: server.client),
    );
  });

  tearDown(() => root.delete(recursive: true));

  test('downloads, verifies and selects the first model', () async {
    final model = fakeCuratedModel();

    final outcome = await downloads.start(model);

    expect(outcome.succeeded, isTrue);
    expect(outcome.stored!.fileName, model.fileName);
    expect(outcome.message, '${model.name} is ready.');
    expect((await LlmSettingsStore().load()).onDeviceModelFile, model.fileName);
    expect(downloads.isEmpty, isTrue);
  });

  test('a second start waits for the running download', () async {
    final model = fakeCuratedModel();
    server.body = StreamController<List<int>>();

    final first = downloads.start(model);
    final second = downloads.start(model);
    server.body!.add(fakeGgufBytes);
    await server.body!.close();

    expect(await second, same(await first));
    expect(server.requests, 1);
  });

  test('pausing keeps what was downloaded for later', () async {
    final model = fakeCuratedModel();
    server.body = StreamController<List<int>>();
    final download = downloads.start(model);
    server.body!.add(fakeGgufBytes.sublist(0, 900));
    while (downloads.stateOf(model)?.receivedBytes != 900) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }

    downloads.pause(model);
    final outcome = await download;

    expect(outcome.paused, isTrue);
    expect(outcome.succeeded, isFalse);
    expect(downloads.stateOf(model), isNull);
    expect(await store.partialBytes(model.fileName), 900);
    await server.body!.close();
  });
}
