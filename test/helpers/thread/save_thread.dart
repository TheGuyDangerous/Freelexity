import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';

import '../app/plugin_mocks.dart';
import '../app/pump.dart';

Directory useDocumentsFolder() {
  final folder = Directory.systemTemp.createTempSync('save_thread_test');
  addTearDown(() => folder.deleteSync(recursive: true));
  mockDocumentsFolder(folder.path);
  return folder;
}

Future<void> tapSaveThread(WidgetTester tester) async {
  await tester.tap(find.byIcon(Iconsax.document_download));
  await pumpUntil(
    tester,
    () => find.text('Thread saved successfully').evaluate().isNotEmpty,
  );
}
