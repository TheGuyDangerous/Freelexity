import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../../../helpers/app/failures.dart';
import '../../../../helpers/llm/download_setup.dart';
import '../../../../helpers/llm/filling_file.dart';

void main() {
  late DownloadSetup setup;

  setUp(() async => setup = await DownloadSetup.create());

  tearDown(() => setup.delete());

  test('stops at a failed write, such as a full disk, and says so', () async {
    var served = 0;
    Stream<List<int>> body() async* {
      for (var i = 0; i < payload.length; i += 500) {
        served++;
        yield payload.sublist(
          i,
          i + 500 > payload.length ? payload.length : i + 500,
        );
      }
    }

    FillingFile? opened;
    final downloader = setup.downloader(
      (_) async => http.StreamedResponse(body(), 200),
      openPart: (file, mode) async =>
          opened = FillingFile(await file.open(mode: mode), 1200),
    );

    await expectLater(
      downloader.download(testModel()).timeout(const Duration(seconds: 5)),
      downloadFailsWith(
        allOf(
          contains('No space left on device'),
          contains('Free up some storage'),
        ),
      ),
    );
    expect(opened!.closed, isTrue);
    expect(await setup.part.length(), 1000);
    expect(
      served,
      lessThan((payload.length / 500).ceil()),
      reason: 'the rest of the file should not be fetched',
    );
    expect(await setup.target.exists(), isFalse);
  });
}
