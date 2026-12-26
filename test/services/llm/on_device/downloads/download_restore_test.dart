import 'package:background_downloader/background_downloader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/downloads/download_restore.dart';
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

  test('shows a download that went on without the app', () async {
    fakes.downloader.remember(
      model,
      TaskStatus.running,
      progress: 0.5,
      requiresWifi: true,
    );

    await downloads.restore();

    expect(downloads.stateOf(model)!.fraction, 0.5);
    expect(downloads.stateOf(model)!.requiresWifi, isTrue);
    expect(fakes.downloader.calls, ['start']);
  });

  test('starts everything again that a restart of the phone stopped', () async {
    fakes.downloader.remember(model, TaskStatus.running);
    fakes.downloader.remember(other, TaskStatus.running);
    fakes.device.lostDownloads = true;
    fakes.downloader.onEnqueue = () => fakes.device.lostDownloads = false;

    await downloads.restore();

    expect(fakes.downloader.calls, ['start', 'enqueue tiny', 'enqueue small']);
  });

  test('a paused download stays paused', () async {
    fakes.downloader.remember(model, TaskStatus.paused, progress: 0.5);
    fakes.device.lostDownloads = true;

    await downloads.restore();

    expect(downloads.stateOf(model)!.isPaused, isTrue);
    expect(fakes.downloader.calls, ['start']);
  });

  test('checks a file that was finished while the app was closed', () async {
    await fakes.writeParts(model);

    await downloads.restore();

    expect((await folder.store.list()).single.fileName, model.fileName);
    expect(downloads.takeMessage(), '${model.name} is ready.');
  });

  test('ends a download whose last message got lost', () async {
    await fakes.writeParts(model);
    fakes.downloader.remember(model, TaskStatus.running);

    await downloads.restore();

    expect(fakes.downloader.calls, ['start', 'enqueue tiny']);
  });

  test('removes a leftover that is too small to go on with', () async {
    await folder.store.directory();
    await folder.writeModel('${model.fileName}.part', [1, 2, 3]);

    await downloads.restore();

    expect(await folder.store.usedBytes(), 0);
    expect(downloads.stateOf(model), isNull);
  });
}
