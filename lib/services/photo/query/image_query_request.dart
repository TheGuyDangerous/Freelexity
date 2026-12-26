import 'dart:convert';
import 'dart:typed_data';

import 'vision_target.dart';

const String imageQueryPrompt =
    'You turn photos into web search queries. Look at the image and write '
    'the one short search query (at most 12 words) that would best help '
    'someone learn about what it shows. Name specific things you can '
    'identify, such as landmarks, products, species or text. Reply with '
    'the query only: no quotes, no explanation.';

String imageQueryRequest(
  VisionTarget target,
  Uint8List bytes,
  String mimeType,
) {
  return jsonEncode({
    'model': target.model,
    'messages': [
      {
        'role': 'user',
        'content': [
          {'type': 'text', 'text': imageQueryPrompt},
          {
            'type': 'image_url',
            'image_url': {
              'url': 'data:$mimeType;base64,${base64Encode(bytes)}',
            },
          },
        ],
      },
    ],
    'temperature': 0.2,
    if (target.isLocal) ...{
      'max_tokens': 60,
      'stream': false,
    } else ...{
      'max_completion_tokens': 60,
      'reasoning_effort': 'none',
    },
  });
}
