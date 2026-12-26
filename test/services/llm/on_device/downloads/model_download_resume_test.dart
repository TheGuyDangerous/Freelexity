import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../../../helpers/llm/download_setup.dart';

void main() {
  late DownloadSetup setup;

  setUp(() async => setup = await DownloadSetup.create());

  tearDown(() => setup.delete());

  test('resumes from the partial file with an HTTP range', () async {
    await setup.part.writeAsBytes(payload.sublist(0, 1500));
    String? range;
    final downloader = setup.downloader((request) async {
      range = request.headers['Range'];
      return http.StreamedResponse(chunksOf(payload.sublist(1500)), 206);
    });
    final progress = <int>[];

    await downloader.download(
      testModel(),
      onProgress: (received, _) => progress.add(received),
    );

    expect(range, 'bytes=1500-');
    expect(progress.first, 1500);
    expect(await setup.target.readAsBytes(), payload);
  });

  test('starts over when the server ignores the range', () async {
    await setup.part.writeAsBytes(List.filled(1500, 9));
    final downloader = setup.downloaderOf(payload);

    await downloader.download(testModel());

    expect(await setup.target.readAsBytes(), payload);
  });

  test('starts over when the range no longer fits the remote file', () async {
    await setup.part.writeAsBytes(List.filled(1500, 9));
    final ranges = <String?>[];
    final downloader = setup.downloader((request) async {
      ranges.add(request.headers['Range']);
      if (request.headers.containsKey('Range')) {
        return http.StreamedResponse(const Stream.empty(), 416);
      }
      return http.StreamedResponse(chunksOf(payload), 200);
    });

    await downloader.download(testModel());

    expect(ranges, ['bytes=1500-', null]);
    expect(await setup.target.readAsBytes(), payload);
  });
}
