import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:freelexity/services/llm/on_device/catalog/curated_model.dart';
import 'package:freelexity/services/llm/on_device/device_memory.dart';
import 'package:freelexity/services/llm/on_device/storage/gguf_file_picker.dart';

final List<int> fakeGgufBytes = [
  0x47,
  0x47,
  0x55,
  0x46,
  for (var i = 0; i < 2000; i++) i % 200,
];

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
