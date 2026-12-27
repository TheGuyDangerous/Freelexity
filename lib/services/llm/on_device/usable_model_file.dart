import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../l10n/l10n.dart';
import '../summarization_provider.dart';
import 'device_conditions.dart';

Future<String> usableModelFile(
  String? path,
  DeviceConditionsReader conditions, {
  required bool isSupported,
}) async {
  if ((await conditions.read()).tooHot) {
    throw SummarizationException(L10n.current.onDeviceTooHot);
  }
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
