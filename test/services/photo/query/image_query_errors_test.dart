import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/photo/query/image_query_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/photo/image_query.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'groqApiKey': 'test-key'});
  });

  for (final (status, message) in [
    (401, 'Groq rejected your API key. Check it in Settings.'),
    (413, 'That image is too large. Try a smaller one.'),
    (429, 'Groq is rate limiting requests. Try again in a moment.'),
    (500, 'Groq could not read the image (error 500).'),
  ]) {
    test('turns HTTP $status into a message for the user', () async {
      final service = queryServiceAnswering(http.Response('{}', status));

      await expectQueryError(service, message);
    });
  }

  test('reports a network failure as an ImageQueryException', () async {
    final service = ImageQueryService(
      client: MockClient((_) async => throw http.ClientException('offline')),
    );

    await expectQueryError(service, contains('Could not reach Groq'));
  });

  test('gives up when Groq does not answer in time', () async {
    final neverAnswered = Completer<http.Response>();
    final service = ImageQueryService(
      timeout: const Duration(milliseconds: 20),
      client: MockClient((_) => neverAnswered.future),
    );

    await expectQueryError(service, contains('took too long'));
  });

  test('waits 30 seconds for Groq by default', () {
    expect(ImageQueryService().timeout, const Duration(seconds: 30));
  });

  for (final (language, status, message) in [
    ('es', 413, 'La imagen es demasiado grande. Prueba con una más pequeña.'),
    ('fr', 500, "Groq n'a pas pu lire l'image (erreur 500)."),
    (
      'hi',
      429,
      'Groq अभी अनुरोध सीमित कर रहा है। थोड़ी देर बाद फिर से कोशिश करें।',
    ),
  ]) {
    test('turns HTTP $status into a $language message', () async {
      useLocale(language);
      final service = queryServiceAnswering(http.Response('{}', status));

      await expectQueryError(service, message);
    });
  }
}
