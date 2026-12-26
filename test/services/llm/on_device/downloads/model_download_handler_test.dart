import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/downloads/model_download_handler.dart';

import '../../../../helpers/llm/download_context.dart';

void main() {
  final handler = modelDownloadHandler();
  late DownloadContext download;

  setUp(() {
    final support = Directory.systemTemp.createTempSync('download_handler');
    download = DownloadContext(support);
    addTearDown(() => support.deleteSync(recursive: true));
  });

  test('asks only for the parts that are not on the phone yet', () async {
    download.writePart(1);

    final response = await handler.onStart(download.context);

    final tasks = response.tasksToEnqueue!.map((r) => r.task).toList();
    expect(tasks.map((task) => task.headers['Range']), [
      'bytes=0-31999999',
      'bytes=64000000-95999999',
      'bytes=96000000-99999999',
    ]);
    expect(tasks.map((task) => task.requiresWiFi), everyElement(isTrue));
    expect(tasks.first.directory, 'models/hundred.gguf.parts');
    expect(response.progress, 0.32);
    expect(response.tasksToEnqueue!.last.progressWeight, 0.04);
  });

  test('is done at once when every part is there', () async {
    [0, 1, 2, 3].forEach(download.writePart);

    final response = await handler.onStart(download.context);

    expect(response.statusUpdate!.status, TaskStatus.complete);
  });

  test('is done after the last part', () async {
    [0, 1, 2].forEach(download.writePart);
    final update = download.update(2, TaskStatus.complete);
    var response = await handler.onSubTaskStatusUpdate(
      download.context,
      update,
    );
    expect(response.statusUpdate, isNull);

    download.writePart(3);
    response = await handler.onSubTaskStatusUpdate(download.context, update);

    expect(response.statusUpdate!.status, TaskStatus.complete);
  });

  test('does not take a part of another size', () async {
    [0, 1, 2].forEach(download.writePart);
    download.writePart(3, bytes: 100);

    final response = await handler.onSubTaskStatusUpdate(
      download.context,
      download.update(3, TaskStatus.complete),
    );

    expect(response.statusUpdate!.status, TaskStatus.failed);
  });

  test('goes on with parts that the system stopped', () async {
    final paused = await handler.onSubTaskStatusUpdate(
      download.context,
      download.update(0, TaskStatus.paused),
    );
    final canceled = await handler.onSubTaskStatusUpdate(
      download.context,
      download.update(3, TaskStatus.canceled),
    );

    expect(paused.taskIdsToResume, ['hundred:0']);
    expect(canceled.tasksToEnqueue!.single.task.taskId, 'hundred:3');
  });

  test('fails with the reason of the part', () async {
    final response = await handler.onSubTaskStatusUpdate(
      download.context,
      download.update(0, TaskStatus.failed, TaskHttpException('No', 503)),
    );

    final error = response.statusUpdate!.exception! as TaskHttpException;
    expect(error.httpResponseCode, 503);
  });
}
