import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/search/search_service.dart';
import 'package:freelexity/utils/ttl_cache.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'json_replies.dart';
import 'search_caller_page.dart';

const _braveResults = {
  'web': {
    'results': [
      {
        'title': 'One',
        'url': 'https://one.example/a',
        'description': 'About <strong>one</strong>.',
      },
      {'title': 'Two', 'url': 'https://two.example/b'},
    ],
  },
};

void chooseLocalModel() => SharedPreferences.setMockInitialValues({
  'braveApiKey': 'brave-key',
  LlmSettingsStore.providerKey: 'localServer',
  LlmSettingsStore.serverEndpointKey: 'http://192.168.1.5:11434',
  LlmSettingsStore.serverModelKey: 'llama3.2:1b',
});

class FakeInternet {
  final int chatStatus;
  final int braveStatus;
  final int pageStatus;
  final List<http.Request> requests = [];

  late final MockClient client = MockClient(_answer);

  FakeInternet({
    this.chatStatus = 200,
    this.braveStatus = 200,
    this.pageStatus = 200,
  });

  Iterable<http.Request> get chatRequests =>
      requests.where((r) => r.url.path == '/v1/chat/completions');

  Future<Map<String, dynamic>?> search(
    WidgetTester tester,
    BuildContext context,
  ) => searchFromCaller(
    tester,
    SearchService(
      httpClient: client,
      resultCache: TtlCache(ttl: const Duration(minutes: 10)),
    ),
    context,
    query: 'what is dart',
    client: client,
  );

  Future<http.Response> _answer(http.Request request) async {
    requests.add(request);
    final host = request.url.host;
    if (host == 'api.search.brave.com') {
      if (braveStatus != 200) return http.Response('', braveStatus);
      return jsonReply(_braveResults);
    }
    if (host == '192.168.1.5') {
      if (chatStatus == 200) return chatReply('Summary from the local model.');
      return jsonReply({'error': 'model "llama3.2:1b" not found'}, chatStatus);
    }
    return http.Response(
      '<html><body><main><p>Text of $host</p></main></body></html>',
      pageStatus,
    );
  }
}
