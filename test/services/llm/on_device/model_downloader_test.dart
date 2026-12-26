import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/model_catalog.dart';
import 'package:freelexity/services/llm/on_device/model_downloader.dart';
import 'package:freelexity/services/llm/on_device/model_store.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;

import '../../../helpers/l10n.dart';

final List<int> _payload = [
  0x47, 0x47, 0x55, 0x46, // GGUF
  for (var i = 0; i < 4096; i++) i % 251,
];

CuratedModel _model({String? sha}) => CuratedModel(
  id: 'test-model',
  name: 'Test model',
  description: 'For tests',
  repo: 'tests/Test-GGUF',
  revision: '0123456789abcdef0123456789abcdef01234567',
  fileName: 'test-model.gguf',
  sizeBytes: _payload.length,
  sha256: sha ?? sha256.convert(_payload).toString(),
  parameters: '1M',
  quantization: 'Q4_K_M',
  ramBytes: 10 * _payload.length,
  license: 'MIT',
);

Stream<List<int>> _chunks(List<int> bytes, {int size = 1000}) async* {
  for (var i = 0; i < bytes.length; i += size) {
    yield bytes.sublist(i, i + size > bytes.length ? bytes.length : i + size);
  }
}

/// A partial file on a disk that is full once [capacity] bytes are in.
class _FillingFile implements RandomAccessFile {
  _FillingFile(this._file, this.capacity);

  final RandomAccessFile _file;
  int capacity;
  bool closed = false;

  @override
  Future<RandomAccessFile> writeFrom(
    List<int> buffer, [
    int start = 0,
    int? end,
  ]) async {
    final length = (end ?? buffer.length) - start;
    if (length > capacity) {
      throw const FileSystemException(
        'Write failed',
        'test-model.gguf.part',
        OSError('No space left on device', 28),
      );
    }
    capacity -= length;
    await _file.writeFrom(buffer, start, end);
    return this;
  }

  @override
  Future<void> close() async {
    closed = true;
    await _file.close();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late Directory dir;
  late ModelStore store;
  late String target;
  late File part;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('model_downloader_test');
    store = ModelStore(directory: () async => dir);
    target = p.join(dir.path, 'test-model.gguf');
    part = File('$target.part');
  });

  tearDown(() async {
    await dir.delete(recursive: true);
  });

  test(
    'downloads, reports progress, verifies and moves the file in place',
    () async {
      late http.BaseRequest sent;
      final downloader = ModelDownloader(
        store: store,
        client: MockClient.streaming((request, _) async {
          sent = request;
          return http.StreamedResponse(
            _chunks(_payload),
            200,
            contentLength: _payload.length,
          );
        }),
      );
      final progress = <int>[];

      final model = await downloader.download(
        _model(),
        onProgress: (received, total) {
          expect(total, _payload.length);
          progress.add(received);
        },
      );

      expect(sent.url, _model().downloadUrl);
      expect(sent.headers.containsKey('Range'), isFalse);
      expect(model.path, target);
      expect(model.curated?.id, 'test-model');
      expect(await File(target).readAsBytes(), _payload);
      expect(await part.exists(), isFalse);
      expect(progress.first, 0);
      expect(progress.last, _payload.length);
      expect(progress, orderedEquals([...progress]..sort()));
    },
  );

  test('resumes from the partial file with an HTTP range', () async {
    await part.writeAsBytes(_payload.sublist(0, 1500));
    String? range;
    final downloader = ModelDownloader(
      store: store,
      client: MockClient.streaming((request, _) async {
        range = request.headers['Range'];
        return http.StreamedResponse(_chunks(_payload.sublist(1500)), 206);
      }),
    );
    final progress = <int>[];

    await downloader.download(
      _model(),
      onProgress: (received, _) => progress.add(received),
    );

    expect(range, 'bytes=1500-');
    expect(progress.first, 1500);
    expect(await File(target).readAsBytes(), _payload);
  });

  test('starts over when the server ignores the range', () async {
    await part.writeAsBytes(List.filled(1500, 9));
    final downloader = ModelDownloader(
      store: store,
      client: MockClient.streaming(
        (_, _) async => http.StreamedResponse(_chunks(_payload), 200),
      ),
    );

    await downloader.download(_model());

    expect(await File(target).readAsBytes(), _payload);
  });

  test('starts over when the range no longer fits the remote file', () async {
    await part.writeAsBytes(List.filled(1500, 9));
    final ranges = <String?>[];
    final downloader = ModelDownloader(
      store: store,
      client: MockClient.streaming((request, _) async {
        ranges.add(request.headers['Range']);
        if (request.headers.containsKey('Range')) {
          return http.StreamedResponse(const Stream.empty(), 416);
        }
        return http.StreamedResponse(_chunks(_payload), 200);
      }),
    );

    await downloader.download(_model());

    expect(ranges, ['bytes=1500-', null]);
    expect(await File(target).readAsBytes(), _payload);
  });

  test(
    'cancelling stops the transfer and keeps the bytes for resuming',
    () async {
      final body = StreamController<List<int>>();
      final token = DownloadCancelToken();
      final downloader = ModelDownloader(
        store: store,
        client: MockClient.streaming(
          (_, _) async => http.StreamedResponse(body.stream, 200),
        ),
      );

      final download = downloader.download(
        _model(),
        cancelToken: token,
        onProgress: (received, _) {
          if (received > 0) token.cancel();
        },
      );
      body.add(_payload.sublist(0, 700));

      await expectLater(download, throwsA(isA<DownloadCancelledException>()));
      expect(token.isCancelled, isTrue);
      expect(await part.readAsBytes(), _payload.sublist(0, 700));
      expect(await File(target).exists(), isFalse);
      await body.close();
    },
  );

  test('a cancelled token stops before any request', () async {
    var calls = 0;
    final downloader = ModelDownloader(
      store: store,
      client: MockClient.streaming((_, _) async {
        calls++;
        return http.StreamedResponse(_chunks(_payload), 200);
      }),
    );

    await expectLater(
      downloader.download(
        _model(),
        cancelToken: DownloadCancelToken()..cancel(),
      ),
      throwsA(isA<DownloadCancelledException>()),
    );
    expect(calls, 0);
  });

  test('deletes a download whose checksum does not match', () async {
    final downloader = ModelDownloader(
      store: store,
      client: MockClient.streaming(
        (_, _) async => http.StreamedResponse(_chunks(_payload), 200),
      ),
    );

    await expectLater(
      downloader.download(_model(sha: 'f' * 64)),
      throwsA(
        isA<ModelDownloadException>().having(
          (e) => e.message,
          'message',
          contains('corrupt'),
        ),
      ),
    );
    expect(await part.exists(), isFalse);
    expect(await File(target).exists(), isFalse);
  });

  test('keeps a download that ended early so it can resume', () async {
    final downloader = ModelDownloader(
      store: store,
      client: MockClient.streaming(
        (_, _) async =>
            http.StreamedResponse(_chunks(_payload.sublist(0, 2000)), 200),
      ),
    );

    await expectLater(
      downloader.download(_model()),
      throwsA(
        isA<ModelDownloadException>().having(
          (e) => e.message,
          'message',
          contains('stopped early'),
        ),
      ),
    );
    expect(await part.length(), 2000);
  });

  test('explains a connection that drops mid-download', () async {
    Stream<List<int>> broken() async* {
      yield _payload.sublist(0, 500);
      throw http.ClientException('Connection reset by peer');
    }

    final downloader = ModelDownloader(
      store: store,
      client: MockClient.streaming(
        (_, _) async => http.StreamedResponse(broken(), 200),
      ),
    );

    await expectLater(
      downloader.download(_model()),
      throwsA(
        isA<ModelDownloadException>().having(
          (e) => e.message,
          'message',
          contains('interrupted'),
        ),
      ),
    );
    expect(await part.length(), 500);
  });

  test('stops at a failed write, such as a full disk, and says so', () async {
    var served = 0;
    Stream<List<int>> body() async* {
      for (var i = 0; i < _payload.length; i += 500) {
        served++;
        yield _payload.sublist(
          i,
          i + 500 > _payload.length ? _payload.length : i + 500,
        );
      }
    }

    _FillingFile? opened;
    final downloader = ModelDownloader(
      store: store,
      client: MockClient.streaming(
        (_, _) async => http.StreamedResponse(body(), 200),
      ),
      openPart: (file, mode) async =>
          opened = _FillingFile(await file.open(mode: mode), 1200),
    );

    await expectLater(
      downloader.download(_model()).timeout(const Duration(seconds: 5)),
      throwsA(
        isA<ModelDownloadException>().having(
          (e) => e.message,
          'message',
          allOf(
            contains('No space left on device'),
            contains('Free up some storage'),
          ),
        ),
      ),
    );
    expect(opened!.closed, isTrue);
    expect(await part.length(), 1000);
    expect(
      served,
      lessThan((_payload.length / 500).ceil()),
      reason: 'the rest of the file should not be fetched',
    );
    expect(await File(target).exists(), isFalse);
  });

  test('explains a partial file that cannot be opened', () async {
    final downloader = ModelDownloader(
      store: store,
      client: MockClient.streaming(
        (_, _) async => http.StreamedResponse(_chunks(_payload), 200),
      ),
      openPart: (file, _) async => throw FileSystemException(
        'Cannot open file',
        file.path,
        const OSError('Read-only file system', 30),
      ),
    );

    await expectLater(
      downloader.download(_model()),
      throwsA(
        isA<ModelDownloadException>().having(
          (e) => e.message,
          'message',
          contains('Read-only file system'),
        ),
      ),
    );
  });

  test('reports HTTP errors', () async {
    final downloader = ModelDownloader(
      store: store,
      client: MockClient.streaming(
        (_, _) async =>
            http.StreamedResponse(Stream.value('gone'.codeUnits), 404),
      ),
    );

    await expectLater(
      downloader.download(_model()),
      throwsA(
        isA<ModelDownloadException>().having(
          (e) => e.message,
          'message',
          contains('HTTP 404'),
        ),
      ),
    );
  });

  test('a finished file is returned without downloading again', () async {
    await File(target).writeAsBytes(_payload);
    var calls = 0;
    final downloader = ModelDownloader(
      store: store,
      client: MockClient.streaming((_, _) async {
        calls++;
        return http.StreamedResponse(_chunks(_payload), 200);
      }),
    );

    final model = await downloader.download(_model());

    expect(model.sizeBytes, _payload.length);
    expect(calls, 0);
  });

  test('sha256OfFile hashes on a background isolate', () async {
    final file = File(p.join(dir.path, 'hash-me'));
    await file.writeAsBytes(_payload);

    expect(await sha256OfFile(file.path), sha256.convert(_payload).toString());
  });

  test('explains a short download in the app language', () async {
    useLocale('fr');
    final downloader = ModelDownloader(
      store: store,
      client: MockClient.streaming(
        (_, _) async =>
            http.StreamedResponse(_chunks(_payload.sublist(0, 2000)), 200),
      ),
    );

    await expectLater(
      downloader.download(_model()),
      throwsA(
        isA<ModelDownloadException>().having(
          (e) => e.message,
          'message',
          startsWith(
            'Le téléchargement s\'est arrêté trop tôt (2\u202F000 octets sur',
          ),
        ),
      ),
    );
  });
}
