import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../../../helpers/llm/download_setup.dart';

import 'package:freelexity/services/llm/on_device/downloads/download_cancel_token.dart';
import 'package:freelexity/services/llm/on_device/downloads/model_download_errors.dart';

void main() {
  late DownloadSetup setup;

  setUp(() async => setup = await DownloadSetup.create());

  tearDown(() => setup.delete());

  test(
    'cancelling stops the transfer and keeps the bytes for resuming',
    () async {
      final body = StreamController<List<int>>();
      final token = DownloadCancelToken();
      final downloader = setup.downloader(
        (_) async => http.StreamedResponse(body.stream, 200),
      );

      final download = downloader.download(
        testModel(),
        cancelToken: token,
        onProgress: (received, _) {
          if (received > 0) token.cancel();
        },
      );
      body.add(payload.sublist(0, 700));

      await expectLater(download, throwsA(isA<DownloadCancelledException>()));
      expect(token.isCancelled, isTrue);
      expect(await setup.part.readAsBytes(), payload.sublist(0, 700));
      expect(await setup.target.exists(), isFalse);
      await body.close();
    },
  );

  test('a cancelled token stops before any request', () async {
    var calls = 0;
    final downloader = setup.downloader((_) async {
      calls++;
      return http.StreamedResponse(chunksOf(payload), 200);
    });

    await expectLater(
      downloader.download(
        testModel(),
        cancelToken: DownloadCancelToken()..cancel(),
      ),
      throwsA(isA<DownloadCancelledException>()),
    );
    expect(calls, 0);
  });
}
