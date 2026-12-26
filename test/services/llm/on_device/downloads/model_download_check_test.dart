import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/app/failures.dart';
import '../../../../helpers/l10n/l10n.dart';
import '../../../../helpers/llm/download_setup.dart';

void main() {
  late DownloadSetup setup;

  setUp(() async => setup = await DownloadSetup.create());

  tearDown(() => setup.delete());

  test('deletes a download whose checksum does not match', () async {
    final downloader = setup.downloaderOf(payload);

    await expectLater(
      downloader.download(testModel(sha: 'f' * 64)),
      downloadFailsWith(contains('corrupt')),
    );
    expect(await setup.part.exists(), isFalse);
    expect(await setup.target.exists(), isFalse);
  });

  test('keeps a download that ended early so it can resume', () async {
    final downloader = setup.downloaderOf(payload.sublist(0, 2000));

    await expectLater(
      downloader.download(testModel()),
      downloadFailsWith(contains('stopped early')),
    );
    expect(await setup.part.length(), 2000);
  });

  test('explains a short download in the app language', () async {
    useLocale('fr');
    final downloader = setup.downloaderOf(payload.sublist(0, 2000));

    await expectLater(
      downloader.download(testModel()),
      downloadFailsWith(
        startsWith(
          'Le téléchargement s\'est arrêté trop tôt (2\u202F000 octets sur',
        ),
      ),
    );
  });
}
