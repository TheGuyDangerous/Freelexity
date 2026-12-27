import 'dart:io';

import 'package:freelexity/services/llm/on_device/storage/model_parts.dart';

void writeEmptyPart(ModelParts parts, int index, {int? bytes}) {
  final file = parts.file(index)..createSync(recursive: true);
  file.openSync(mode: FileMode.write)
    ..truncateSync(bytes ?? parts.bytesOf(index))
    ..closeSync();
}
