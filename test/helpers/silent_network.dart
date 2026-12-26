import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void useSilentNetwork() {
  final overrides = HttpOverrides.current;
  HttpOverrides.global = SilentNetwork();
  addTearDown(() => HttpOverrides.global = overrides);
}

class SilentNetwork extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => SilentClient();
}

class SilentClient extends Fake implements HttpClient {
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) =>
      Completer<HttpClientRequest>().future;

  @override
  void close({bool force = false}) {}
}
