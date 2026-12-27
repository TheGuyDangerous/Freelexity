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

  test('says before the start that the storage is too small', () async {
    fakes.device.freeBytes = 1000;

    await downloads.start(model, requiresWifi: true);

    expect(fakes.downloader.calls, isEmpty);
    expect(downloads.stateOf(model), isNull);
    expect(downloads.takeMessage(), startsWith('Not enough storage.'));
    expect(downloads.takeMessage(), isNull, reason: 'shown once');
  });

  test('counts the storage that other downloads still need', () async {
    await downloads.start(other, requiresWifi: true);
    final parts = await folder.store.partsOf(model);
    fakes.device.freeBytes = parts.totalBytes + parts.partBytes;

    await downloads.start(model, requiresWifi: true);

    expect(fakes.downloader.calls, ['enqueue small on Wi-Fi']);
    expect(downloads.takeMessage(), startsWith('Not enough storage.'));
  });
}
