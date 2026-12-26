import 'package:http/testing.dart';

import '../search/json_replies.dart';

MockClient serverWith(List<String> models) => replyingClient(
  jsonReply({
    'data': [
      for (final model in models) {'id': model},
    ],
  }),
);
