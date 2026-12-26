import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:freelexity/services/llm/on_device/device_memory.dart';
import 'package:freelexity/services/llm/on_device/gguf_file_picker.dart';
import 'package:freelexity/services/llm/on_device/model_catalog.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// A tiny valid GGUF file body (magic bytes plus filler).
final List<int> fakeGgufBytes = [
  0x47, 0x47, 0x55, 0x46, // GGUF
  for (var i = 0; i < 2000; i++) i % 200,
];

/// A catalog-shaped model small enough to download in tests.
CuratedModel fakeCuratedModel({String id = 'tiny', int ramBytes = 1000}) =>
    CuratedModel(
      id: id,
      name: 'Tiny $id',
      description: 'Test model',
      repo: 'tests/Tiny-GGUF',
      revision: '0123456789abcdef0123456789abcdef01234567',
      fileName: '$id.gguf',
      sizeBytes: fakeGgufBytes.length,
      sha256: sha256.convert(fakeGgufBytes).toString(),
      parameters: '1M',
      quantization: 'Q4_K_M',
      ramBytes: ramBytes,
      license: 'MIT',
    );

/// Serves [fakeGgufBytes] for any download, in 500-byte chunks. Set [body]
/// to control the stream yourself.
class FakeModelServer {
  // The test that sets it closes it.
  // ignore: close_sinks
  StreamController<List<int>>? body;
  int requests = 0;

  late final MockClient client = MockClient.streaming((request, _) async {
    requests++;
    final controlled = body;
    if (controlled != null) {
      return http.StreamedResponse(controlled.stream, 200);
    }
    return http.StreamedResponse(
      _chunks(),
      200,
      contentLength: fakeGgufBytes.length,
    );
  });

  Stream<List<int>> _chunks() async* {
    for (var i = 0; i < fakeGgufBytes.length; i += 500) {
      final end = i + 500 > fakeGgufBytes.length
          ? fakeGgufBytes.length
          : i + 500;
      yield fakeGgufBytes.sublist(i, end);
    }
  }
}

/// Returns a scripted file instead of opening the platform picker.
class FakeGgufFilePicker implements GgufFilePicker {
  PickedFile? next;
  int calls = 0;

  @override
  Future<PickedFile?> pick({void Function(bool copying)? onCopying}) async {
    calls++;
    return next;
  }
}

DeviceMemory fakeMemory({
  required int total,
  required int available,
}) => DeviceMemory(
  readMeminfo: () async =>
      'MemTotal: ${total ~/ 1024} kB\nMemAvailable: ${available ~/ 1024} kB\n',
);

Future<String> writeTempGguf(Directory dir, String name) async {
  final file = File('${dir.path}/$name');
  await file.writeAsBytes(fakeGgufBytes);
  return file.path;
}
