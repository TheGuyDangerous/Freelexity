import 'dart:io';

import 'package:file_picker/file_picker.dart';

import '../../../../l10n/l10n.dart';

class PickedFile {
  const PickedFile({required this.path, required this.isTemporaryCopy});

  final String path;

  final bool isTemporaryCopy;
}

abstract interface class GgufFilePicker {
  Future<PickedFile?> pick({void Function(bool copying)? onCopying});
}

class PlatformGgufFilePicker implements GgufFilePicker {
  const PlatformGgufFilePicker();

  @override
  Future<PickedFile?> pick({void Function(bool copying)? onCopying}) async {
    final file = await FilePicker.pickFile(
      dialogTitle: L10n.current.modelsPickerTitle,
      type: FileType.any,
      onFileLoading: (status) =>
          onCopying?.call(status == FilePickerStatus.picking),
    );
    onCopying?.call(false);
    final path = file?.path;
    if (path == null) return null;
    return PickedFile(
      path: path,
      isTemporaryCopy: Platform.isAndroid || Platform.isIOS,
    );
  }
}
