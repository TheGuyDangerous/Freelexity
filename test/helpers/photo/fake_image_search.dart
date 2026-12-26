import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/photo/image_search_service.dart';
import 'package:freelexity/services/photo/query/image_query_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fake_photo_picker.dart';
import 'image_query.dart';

ImageQueryService fakeDescriber({
  bool hasModel = true,
  String query = 'Golden Gate Bridge history',
  int status = 200,
  Future<void>? hold,
  List<http.Request>? requests,
}) => ImageQueryService(
  readLlmSettings: () async => LlmSettings(
    provider: SummarizationProviderType.localServer,
    serverEndpoint: 'http://192.168.1.10:11434',
    serverModel: hasModel ? 'llava:7b' : '',
  ),
  client: MockClient((request) async {
    requests?.add(request);
    if (hold != null) await hold;
    return status == 200 ? modelAnswer(query) : http.Response('{}', status);
  }),
);

ImageSearchService fakeImageSearch({
  FakePhotoPicker? picker,
  ImageQueryService? describer,
}) => ImageSearchService(
  picker: picker ?? FakePhotoPicker(image: testPhoto),
  describer: describer ?? fakeDescriber(),
);
