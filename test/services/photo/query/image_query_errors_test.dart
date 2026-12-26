import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/photo/query/image_query_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/llm/chosen_model.dart';
import '../../../helpers/photo/image_query.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(chosenModel));

  test('a server that refuses the app is named', () async {
    final service = queryServiceAnswering(http.Response('{}', 401));

    await expectQueryError(service, contains('192.168.1.10'));
  });

  for (final locale in translatedLocales) {
    final language = locale.languageCode;
    test('says in $language that the model cannot read images', () async {
      useLocale(language);
      final service = queryServiceAnswering(http.Response('{}', 400));

      await expectQueryError(
        service,
        stringsFor(language).photoSearchLocalFailed('llava:7b'),
      );
    });
  }

  test('reports a network failure as an ImageQueryException', () async {
    final service = ImageQueryService(
      client: MockClient((_) async => throw http.ClientException('offline')),
    );

    await expectQueryError(service, contains('192.168.1.10'));
  });

  test('gives up when the server does not answer in time', () async {
    final neverAnswered = Completer<http.Response>();
    final service = ImageQueryService(
      timeout: const Duration(milliseconds: 20),
      client: MockClient((_) => neverAnswered.future),
    );

    await expectQueryError(service, contains('took too long'));
  });

  test('waits 90 seconds by default', () {
    expect(ImageQueryService().timeout, const Duration(seconds: 90));
  });
}
