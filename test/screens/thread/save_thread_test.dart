import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:iconsax/iconsax.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/plugin_mocks.dart';
import '../../helpers/pump.dart';

void main() {
  testWidgets('a saved thread is remembered by its file name', (tester) async {
    SharedPreferences.setMockInitialValues({});
    mockTtsChannel();
    final documents = Directory.systemTemp.createTempSync('save_thread_test');
    addTearDown(() => documents.deleteSync(recursive: true));
    mockDocumentsFolder(documents.path);
    await tester.pumpWidget(
      const MaterialApp(
        home: ThreadScreen(
          query: 'jaguar',
          searchResults: [],
          summary: 'A big cat.',
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byIcon(Iconsax.document_download));
    await pumpUntil(
      tester,
      () => find.text('Thread saved successfully').evaluate().isNotEmpty,
    );

    final prefs = await SharedPreferences.getInstance();
    final saved = jsonDecode(
      prefs.getStringList('saved_threads')!.single,
    ) as Map<String, dynamic>;
    // Not a full path: iOS changes the folder with every update of the app.
    expect(saved['path'], matches(r'^thread_\d+\.json$'));
    expect(File('${documents.path}/${saved['path']}').existsSync(), isTrue);
    await tester.pump(const Duration(seconds: 5));
  });
}
