import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

MockClient fakeApis({Object? braveImages, List<Uri>? requested}) {
  return MockClient((request) async {
    requested?.add(request.url);
    if (request.url.path == '/res/v1/images/search') {
      return http.Response(
        jsonEncode(braveImages ?? {'results': <dynamic>[]}),
        200,
      );
    }
    return http.Response('', 404);
  });
}
