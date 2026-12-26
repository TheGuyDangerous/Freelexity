import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class SavedThreads {
  const SavedThreads();

  Future<File> fileFor(String name) async {
    final directory = await getApplicationDocumentsDirectory();
    return File(p.join(directory.path, name));
  }

  Future<File?> find(String stored) async {
    if (p.isAbsolute(stored)) {
      final file = File(stored);
      if (await file.exists()) return file;
    }
    final file = await fileFor(p.basename(stored));
    return await file.exists() ? file : null;
  }
}
