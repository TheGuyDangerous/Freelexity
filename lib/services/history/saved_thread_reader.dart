import 'dart:convert';

import '../../models/saved_thread.dart';
import 'saved_threads.dart';

class SavedThreadReader {
  Future<SavedThread?> read(String path) async {
    try {
      final file = await const SavedThreads().find(path);
      if (file == null) return null;
      final thread = jsonDecode(await file.readAsString());
      return SavedThread.fromJson(thread as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}
