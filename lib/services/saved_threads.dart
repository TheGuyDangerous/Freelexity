import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// The files of saved threads, in the app's documents folder.
///
/// Only a file's name is worth keeping: on iOS the folder gets a new path with
/// every update or reinstall of the app, while the files in it stay.
class SavedThreads {
  const SavedThreads();

  /// Where a thread is saved under [name].
  Future<File> fileFor(String name) async {
    final directory = await getApplicationDocumentsDirectory();
    return File(p.join(directory.path, name));
  }

  /// The file that was saved as [stored], a name or, from older versions of
  /// the app, a full path. Null when it is gone.
  Future<File?> find(String stored) async {
    if (p.isAbsolute(stored)) {
      final file = File(stored);
      if (await file.exists()) return file;
    }
    final file = await fileFor(p.basename(stored));
    return await file.exists() ? file : null;
  }
}
