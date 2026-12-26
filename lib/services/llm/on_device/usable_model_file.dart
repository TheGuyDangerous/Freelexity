import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../l10n/l10n.dart';
import '../summarization_provider.dart';

Future<String> usableModelFile(
  String? path, {
  required bool isSupported,
}) async {
  if (!isSupported) {
    throw SummarizationException(L10n.current.onDeviceUnsupportedCpu);
  }
  if (path == null || path.isEmpty) {
    throw SummarizationException(L10n.current.onDeviceNoModel);
  }
  if (!await File(path).exists()) {
    throw SummarizationException(
      L10n.current.onDeviceModelMissing(p.basename(path)),
    );
  }
  return path;
}
