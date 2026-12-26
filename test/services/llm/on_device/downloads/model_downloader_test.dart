import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/downloads/model_checksum.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../../../../helpers/llm/download_setup.dart';

void main() {
  late DownloadSetup setup;

  setUp(() async => setup = await DownloadSetup.create());

  tearDown(() => setup.delete());

  test(
    'downloads, reports progress, verifies and moves the file in place',
    () async {
      late http.BaseRequest sent;
      final downloader = setup.downloader((request) async {
        sent = request;
        return http.StreamedResponse(
          chunksOf(payload),
          200,
          contentLength: payload.length,
        );
      });
      final progress = <int>[];

      final model = await downloader.download(
        testModel(),
        onProgress: (received, total) {
          expect(total, payload.length);
          progress.add(received);
        },
      );

      expect(sent.url, testModel().downloadUrl);
      expect(sent.headers.containsKey('Range'), isFalse);
      expect(model.path, setup.target.path);
      expect(model.curated?.id, 'test-model');
      expect(await setup.target.readAsBytes(), payload);
      expect(await setup.part.exists(), isFalse);
      expect(progress.first, 0);
      expect(progress.last, payload.length);
      expect(progress, orderedEquals([...progress]..sort()));
    },
  );

  test('a finished file is returned without downloading again', () async {
    await setup.target.writeAsBytes(payload);
    var calls = 0;
    final downloader = setup.downloader((_) async {
      calls++;
      return http.StreamedResponse(chunksOf(payload), 200);
    });

    final model = await downloader.download(testModel());

    expect(model.sizeBytes, payload.length);
    expect(calls, 0);
  });

  test('sha256OfFile hashes on a background isolate', () async {
    final file = File(p.join(setup.dir.path, 'hash-me'));
    await file.writeAsBytes(payload);

    expect(await sha256OfFile(file.path), sha256.convert(payload).toString());
  });
}
