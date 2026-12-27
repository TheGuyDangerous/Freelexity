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
    await downloads.start(model, requiresWifi: false);
  });

  tearDown(() => folder.delete());

  test('follows progress, pause and resume', () async {
    fakes.progress(model, 0.5);
    expect(downloads.stateOf(model)!.receivedBytes, model.sizeBytes ~/ 2);

    await fakes.report(model, TaskStatus.paused);
    expect(downloads.stateOf(model)!.isPaused, isTrue);
    expect(downloads.stateOf(model)!.fraction, 0.5);

    await fakes.report(model, TaskStatus.running);
    expect(downloads.stateOf(model)!.isPaused, isFalse);
  });

  test('checks and stores a finished model, also when told twice', () async {
    await fakes.writeParts(model);
    final steps = <bool>[];
    downloads.addListener(
      () => steps.add(downloads.stateOf(model)?.isChecking ?? false),
    );

    await Future.wait([
      fakes.report(model, TaskStatus.complete),
      fakes.report(model, TaskStatus.complete),
    ]);
    fakes.progress(model, 1);

    expect(steps, [true, false]);
    expect((await folder.store.list()).single.fileName, model.fileName);
    expect(downloads.takeMessage(), '${model.name} is ready.');
    expect(downloads.stateOf(model), isNull);
  });

  test('two models do not disturb each other', () async {
    await downloads.start(other, requiresWifi: false);
    fakes.progress(other, 0.25);

    await fakes.complete(model);

    expect(downloads.stateOf(model), isNull);
    expect(downloads.stateOf(other)!.fraction, 0.25);
  });

  test('explains a failure and keeps the parts for the next try', () async {
    await fakes.writeParts(model);

    await fakes.report(model, TaskStatus.failed, TaskHttpException('', 503));

    expect(downloads.takeMessage(), contains('HTTP 503'));
    expect(downloads.stateOf(model), isNull);
    expect(await folder.store.usedBytes(), model.sizeBytes);
  });

  test('explains wrong bytes', () async {
    await fakes.complete(model, [...fakeGgufBytes]..last = 77);

    expect(downloads.takeMessage(), contains('corrupt'));
    expect(await folder.store.list(), isEmpty);
  });
}
