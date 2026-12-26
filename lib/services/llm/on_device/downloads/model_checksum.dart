import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart' as crypto;

import '../../../../l10n/l10n.dart';
import '../../../../utils/format/number_formatter.dart';
import '../catalog/curated_model.dart';
import 'model_download_errors.dart';

typedef FileHasher = Future<String> Function(String path);

Future<String> sha256OfFile(String path) => Isolate.run(() async {
  final digest = await crypto.sha256.bind(File(path).openRead()).first;
  return digest.toString();
});

Future<void> checkModelFile(
  CuratedModel model,
  File file,
  FileHasher hasher,
) async {
  final size = await file.length();
  if (size > model.sizeBytes) await file.delete();
  if (size != model.sizeBytes) {
    throw ModelDownloadException(
      L10n.current.downloadIncomplete(
        formatNumber(size, L10n.current),
        formatNumber(model.sizeBytes, L10n.current),
      ),
    );
  }
  final digest = await hasher(file.path);
  if (digest.toLowerCase() != model.sha256.toLowerCase()) {
    await file.delete();
    throw ModelDownloadException(L10n.current.downloadCorrupt);
  }
}
