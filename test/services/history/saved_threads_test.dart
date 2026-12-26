import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/history/saved_threads.dart';

import '../../helpers/app/plugin_mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory documents;

  setUp(() {
    documents = Directory.systemTemp.createTempSync('saved_threads_test');
    mockDocumentsFolder(documents.path);
  });
  tearDown(() => documents.deleteSync(recursive: true));

  test('finds a file by the name it was saved under', () async {
    final saved = await const SavedThreads().fileFor('thread_1.json');
    saved.writeAsStringSync('{}');

    final found = await const SavedThreads().find('thread_1.json');

    expect(found?.path, '${documents.path}/thread_1.json');
  });

  test('finds a file whose folder moved', () async {
    File('${documents.path}/thread_1.json').writeAsStringSync('{}');

    final found = await const SavedThreads().find(
      '/var/mobile/Application/OLD/Documents/thread_1.json',
    );

    expect(found?.path, '${documents.path}/thread_1.json');
  });

  test('prefers a full path that still exists', () async {
    final elsewhere = Directory.systemTemp.createTempSync('elsewhere');
    addTearDown(() => elsewhere.deleteSync(recursive: true));
    final file = File('${elsewhere.path}/thread_1.json')
      ..writeAsStringSync('{}');
    File('${documents.path}/thread_1.json').writeAsStringSync('{}');

    expect((await const SavedThreads().find(file.path))?.path, file.path);
  });

  test('finds nothing when the file is gone', () async {
    expect(await const SavedThreads().find('thread_1.json'), isNull);
    expect(await const SavedThreads().find('/gone/thread_1.json'), isNull);
  });
}
