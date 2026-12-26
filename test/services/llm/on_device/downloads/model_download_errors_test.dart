import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../../../helpers/llm/download_setup.dart';
import '../../../../helpers/app/failures.dart';

void main() {
  late DownloadSetup setup;

  setUp(() async => setup = await DownloadSetup.create());

  tearDown(() => setup.delete());

  test('explains a connection that drops mid-download', () async {
    Stream<List<int>> broken() async* {
      yield payload.sublist(0, 500);
      throw http.ClientException('Connection reset by peer');
    }

    final downloader = setup.downloader(
      (_) async => http.StreamedResponse(broken(), 200),
    );

    await expectLater(
      downloader.download(testModel()),
      downloadFailsWith(contains('interrupted')),
    );
    expect(await setup.part.length(), 500);
  });

  test('explains a partial file that cannot be opened', () async {
    final downloader = setup.downloader(
      (_) async => http.StreamedResponse(chunksOf(payload), 200),
      openPart: (file, _) async => throw FileSystemException(
        'Cannot open file',
        file.path,
        const OSError('Read-only file system', 30),
      ),
    );

    await expectLater(
      downloader.download(testModel()),
      downloadFailsWith(contains('Read-only file system')),
    );
  });

  test('reports HTTP errors', () async {
    final downloader = setup.downloader(
      (_) async => http.StreamedResponse(Stream.value('gone'.codeUnits), 404),
    );

    await expectLater(
      downloader.download(testModel()),
      downloadFailsWith(contains('HTTP 404')),
    );
  });
}
