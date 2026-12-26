import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/search/search_service.dart';
import 'package:freelexity/utils/ttl_cache.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_search_provider.dart';
import 'json_replies.dart';
import 'search_caller_page.dart';

void chooseLocalModel() => SharedPreferences.setMockInitialValues({
  LlmSettingsStore.providerKey: 'localServer',
  LlmSettingsStore.serverEndpointKey: 'http://192.168.1.5:11434',
  LlmSettingsStore.serverModelKey: 'llama3.2:1b',
});

class FakeInternet {
  final int chatStatus;
  final int pageStatus;
  final List<http.Request> requests = [];
  final FakeSearchProvider provider = FakeSearchProvider();

  late final MockClient client = MockClient(_answer);

  FakeInternet({this.chatStatus = 200, this.pageStatus = 200});

  Iterable<http.Request> get chatRequests =>
      requests.where((r) => r.url.path == '/v1/chat/completions');

  Future<Map<String, dynamic>?> search(
    WidgetTester tester,
    BuildContext context,
  ) => searchFromCaller(
    tester,
    SearchService(
      provider: provider,
      resultCache: TtlCache(ttl: const Duration(minutes: 10)),
    ),
    context,
    query: 'what is dart',
    client: client,
  );

  Future<http.Response> _answer(http.Request request) async {
    requests.add(request);
    final host = request.url.host;
    if (host == '192.168.1.5') {
      if (chatStatus == 200) return chatReply('Summary from the local model.');
      return jsonReply({'error': 'model "llama3.2:1b" not found'}, chatStatus);
    }
    return http.Response(
      '<html><body><main><p>Text of $host and all it says.</p></main></body></html>',
      pageStatus,
    );
  }
}
