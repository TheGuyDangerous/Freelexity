import 'dart:convert';
import 'dart:io';

import 'package:freelexity/services/llm/llm_settings.dart';

class StandInWriter {
  final HttpServer _server;
  final List<String> prompts = [];

  StandInWriter._(this._server);

  static Future<StandInWriter> start() async {
    final writer = StandInWriter._(
      await HttpServer.bind(InternetAddress.loopbackIPv4, 0),
    );
    writer._server.listen(writer._answer);
    return writer;
  }

  Map<String, Object> get settings => {
    LlmSettingsStore.providerKey: 'localServer',
    LlmSettingsStore.serverEndpointKey: 'http://127.0.0.1:${_server.port}',
    LlmSettingsStore.serverModelKey: 'stand-in',
  };

  Future<void> _answer(HttpRequest request) async {
    prompts.add(await utf8.decodeStream(request));
    request.response
      ..headers.contentType = ContentType.json
      ..write(
        jsonEncode({
          'choices': [
            {
              'message': {
                'content': 'The jaguar is the largest cat of the Americas.',
              },
            },
          ],
        }),
      );
    await request.response.close();
  }

  Future<void> close() => _server.close(force: true);
}
