import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../test/helpers/llm/fake_claude.dart';

const _models = [
  'claude-opus-5-5',
  'claude-sonnet-5-5',
  'claude-haiku-5-5',
  'claude-fable-5-2',
  'claude-opus-5',
  'claude-sonnet-5',
];

const _answer =
    'The jaguar is the largest cat of the Americas and the third largest '
    'in the world, after the tiger and the lion. It lives in rainforests, '
    'swamps and dry woodland from Mexico to northern Argentina, swims well '
    'and has the strongest bite of all big cats for its size.';

final http.Client slowClaude = MockClient.streaming((request, body) async {
  final path = request.url.path;
  if (path.endsWith('/models')) return _reply([jsonEncode(_modelList)]);
  final sent = await body.bytesToString();
  final model = (jsonDecode(sent) as Map<String, dynamic>)['model'] as String;
  final words = _answer.split(' ').map((word) => '$word ').toList();
  return _reply([
    for (final event in claudeEvents(words, model: model))
      'data: ${jsonEncode(event)}\n\n',
  ], pause: const Duration(milliseconds: 150));
});

final _modelList = {
  'data': [
    for (final id in _models)
      {
        'id': id,
        'capabilities': {
          'effort': {'supported': true},
          'image_input': {'supported': true},
        },
      },
  ],
};

http.StreamedResponse _reply(
  List<String> parts, {
  Duration pause = Duration.zero,
}) => http.StreamedResponse(
  Stream.fromIterable(parts)
      .asyncMap((part) => Future.delayed(pause, () => utf8.encode(part))),
  200,
);
