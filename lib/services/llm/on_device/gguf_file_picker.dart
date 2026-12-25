import 'dart:io';

import 'package:file_picker/file_picker.dart';

import '../../../l10n/l10n.dart';

/// A file the user picked to import.
class PickedFile {
  const PickedFile({required this.path, required this.isTemporaryCopy});

  final String path;

  /// True when the picker handed over its own copy (Android and iOS copy
  /// picked documents into the app cache), which can be deleted once
  /// imported to free the space twice over.
  final bool isTemporaryCopy;
}

/// Lets the user choose a GGUF file. Behind an interface so the model
/// manager can be tested without the platform picker.
abstract interface class GgufFilePicker {
  /// Returns the picked file, or null if the user cancelled.
  /// [onCopying] is called while the platform copies a large file.
  Future<PickedFile?> pick({void Function(bool copying)? onCopying});
}

class PlatformGgufFilePicker implements GgufFilePicker {
  const PlatformGgufFilePicker();

  @override
  Future<PickedFile?> pick({void Function(bool copying)? onCopying}) async {
    // GGUF has no registered MIME type, so filtering by extension does not
    // work on Android; the model store checks the file header instead.
    final result = await FilePicker.pickFiles(
      dialogTitle: L10n.current.modelsPickerTitle,
      type: FileType.any,
      onFileLoading: (status) =>
          onCopying?.call(status == FilePickerStatus.picking),
    );
    onCopying?.call(false);
    final path = result?.files.single.path;
    if (path == null) return null;
    return PickedFile(
      path: path,
      isTemporaryCopy: Platform.isAndroid || Platform.isIOS,
    );
  }
}
