import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:freelexity/services/llm/on_device/downloads/model_downloader.dart';
import 'package:freelexity/services/llm/on_device/storage/model_store.dart';
import 'package:freelexity/services/llm/on_device/downloads/model_transfer.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:freelexity/services/llm/on_device/catalog/curated_model.dart';

final List<int> payload = [
  0x47,
  0x47,
  0x55,
  0x46,
  for (var i = 0; i < 4096; i++) i % 251,
];

CuratedModel testModel({String? sha}) => CuratedModel(
  id: 'test-model',
  name: 'Test model',
  description: 'For tests',
  repo: 'tests/Test-GGUF',
  revision: '0123456789abcdef0123456789abcdef01234567',
  fileName: 'test-model.gguf',
  sizeBytes: payload.length,
  sha256: sha ?? sha256.convert(payload).toString(),
  parameters: '1M',
  quantization: 'Q4_K_M',
  ramBytes: 10 * payload.length,
  license: 'MIT',
);

Stream<List<int>> chunksOf(List<int> bytes, {int size = 1000}) async* {
  for (var i = 0; i < bytes.length; i += size) {
    yield bytes.sublist(i, i + size > bytes.length ? bytes.length : i + size);
  }
}

class DownloadSetup {
  final Directory dir;

  DownloadSetup(this.dir);

  static Future<DownloadSetup> create() async =>
      DownloadSetup(await Directory.systemTemp.createTemp('download_test'));

  File get target => File(p.join(dir.path, 'test-model.gguf'));

  File get part => File('${target.path}.part');

  Future<void> delete() => dir.delete(recursive: true);

  ModelDownloader downloader(
    Future<http.StreamedResponse> Function(http.BaseRequest request) answer, {
    PartFileOpener? openPart,
  }) => ModelDownloader(
    store: ModelStore(directory: () async => dir),
    client: MockClient.streaming((request, _) => answer(request)),
    openPart: openPart,
  );

  ModelDownloader downloaderOf(List<int> bytes) =>
      downloader((_) async => http.StreamedResponse(chunksOf(bytes), 200));
}
