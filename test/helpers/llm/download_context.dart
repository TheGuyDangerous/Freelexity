import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:freelexity/services/llm/on_device/catalog/curated_model.dart';
import 'package:freelexity/services/llm/on_device/downloads/model_download_task.dart';
import 'package:freelexity/services/llm/on_device/storage/model_parts.dart';

import 'empty_part.dart';

const CuratedModel hundredMegabytes = CuratedModel(
  id: 'hundred',
  name: 'Hundred',
  description: 'For tests',
  repo: 'tests/Hundred-GGUF',
  revision: '0123456789abcdef0123456789abcdef01234567',
  fileName: 'hundred.gguf',
  sizeBytes: 100 * megabyte,
  sha256: '',
  parameters: '1M',
  quantization: 'Q4_K_M',
  ramBytes: 1,
  license: 'MIT',
);

class DownloadContext {
  final Directory support;

  DownloadContext(this.support);

  final LogicalTask task = modelDownloadTask(
    hundredMegabytes,
    requiresWifi: true,
  );

  late final ModelParts parts = ModelParts(
    '${support.path}/models/hundred.gguf',
    totalBytes: hundredMegabytes.sizeBytes,
  );

  late final LogicalTaskContext context = LogicalTaskContext(
    task: task,
    state: const {},
    activeSubTaskIds: const [],
    workingDirectoryRelativePath: 'work',
    baseDirectories: {BaseDirectory.applicationSupport: support.path},
  );

  void writePart(int index, {int? bytes}) =>
      writeEmptyPart(parts, index, bytes: bytes);

  TaskStatusUpdate update(
    int index,
    TaskStatus status, [
    TaskException? exception,
  ]) =>
      TaskStatusUpdate(partRequest(task, parts, index).task, status, exception);
}
