import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/local_server/local_server_provider.dart';
import 'package:http/testing.dart';

import '../../../helpers/app/failures.dart';
import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/llm/local_server_with.dart';

void main() {
  test('reports a connection in French, with the right plural', () async {
    useLocale('fr');
    Future<String> testWith(List<String> models) async =>
        (await LocalServerProvider(
          endpoint: 'http://host:1234',
          model: '',
          client: serverWith(models),
        ).testConnection()).message;

    expect(
      await testWith(['a']),
      'Connecté à http://host:1234 (1 modèle disponible).',
    );
    expect(
      await testWith(['a', 'b']),
      'Connecté à http://host:1234 (2 modèles disponibles).',
    );
  });

  test('explains an unreachable server in Spanish', () async {
    useLocale('es');
    final provider = LocalServerProvider(
      endpoint: 'http://10.0.0.9:11434',
      model: 'm',
      client: MockClient((_) async => throw const SocketException('down')),
    );

    await expectLater(
      provider.listModels(),
      failsWith(
        contains(
          'No se pudo conectar con el servidor local en http://10.0.0.9:11434',
        ),
      ),
    );
  });

  test('names the timeout in Hindi', () async {
    useLocale('hi');
    final provider = LocalServerProvider(
      endpoint: 'http://10.0.0.9:11434',
      model: '',
      connectTimeout: const Duration(seconds: 8),
      client: MockClient((_) async => throw TimeoutException('slow')),
    );

    await expectLater(
      provider.listModels(),
      failsWith(
        contains('http://10.0.0.9:11434 ने 8 सेकंड के अंदर जवाब नहीं दिया।'),
      ),
    );
  });

  test('rejects an address in French', () async {
    useLocale('fr');
    final result = await LocalServerProvider(
      endpoint: 'ftp://nope',
      model: '',
      client: serverWith(['a']),
    ).testConnection();

    expect(result.message, startsWith('«\u00A0ftp://nope\u00A0» n\'est pas'));
  });
}
