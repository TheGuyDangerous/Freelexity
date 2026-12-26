import 'package:background_downloader/background_downloader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/downloads/download_controls.dart';
import 'package:freelexity/services/llm/on_device/downloads/model_downloads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/llm/fake_downloads.dart';
import '../../../../helpers/llm/model_folder.dart';
import '../../../../helpers/llm/model_manager_fakes.dart';

void main() {
  final model = fakeCuratedModel();
  final other = fakeCuratedModel(id: 'small');
  late ModelFolder folder;
  late FakeDownloads fakes;
  late ModelDownloads downloads;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    folder = await ModelFolder.create();
    fakes = FakeDownloads(folder.store);
    downloads = fakes.downloads;
  });

  tearDown(() => folder.delete());

  test('starts a download and asks for notifications only once', () async {
    await downloads.start(model, requiresWifi: true);
    await downloads.start(other, requiresWifi: false);

    expect(fakes.downloader.calls, ['enqueue tiny on Wi-Fi', 'enqueue small']);
    expect(downloads.stateOf(model)!.requiresWifi, isTrue);
    expect(downloads.activeCount, 2);
    expect(fakes.permission.requests, 1);
  });

  test('keeps to Wi-Fi after a pause', () async {
    await downloads.start(model, requiresWifi: true);

    await downloads.resume(model);
    fakes.downloader.records.clear();
    await downloads.resume(model);

    expect(fakes.downloader.calls, [
      'enqueue tiny on Wi-Fi',
      'resume tiny on Wi-Fi',
      'resume tiny on Wi-Fi',
      'enqueue tiny on Wi-Fi',
    ]);
  });

  test('explains a download the system does not take', () async {
    fakes.downloader.accepts = false;

    await downloads.start(model, requiresWifi: true);

    expect(downloads.stateOf(model), isNull);
    expect(downloads.takeMessage(), contains('interrupted'));
  });

  test('cancel deletes what was downloaded', () async {
    await downloads.start(model, requiresWifi: true);
    await fakes.writeParts(model);

    await downloads.cancel(model);
    await fakes.report(model, TaskStatus.canceled);

    expect(downloads.stateOf(model), isNull);
    expect(await folder.store.usedBytes(), 0);
  });

  test('a late cancel does not touch a download that runs again', () async {
    await downloads.start(model, requiresWifi: true);
    await fakes.writeParts(model);

    await downloads.discard(model);

    expect(downloads.stateOf(model), isNotNull);
    expect(await folder.store.usedBytes(), model.sizeBytes);
  });
}
