import 'dart:async';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../../l10n/l10n.dart';
import 'image_query_errors.dart';
import 'image_query_request.dart';
import 'image_query_text.dart';
import 'vision_target.dart';

Future<String> askVisionServer(
  VisionTarget target,
  Uint8List bytes,
  String mimeType, {
  required http.Client? client,
  required Duration timeout,
}) async {
  final request = imageQueryRequest(target, bytes, mimeType);
  final sender = client ?? http.Client();
  final http.Response response;
  try {
    response = await sender
        .post(target.url, headers: target.headers, body: request)
        .timeout(timeout);
  } on TimeoutException {
    throw ImageQueryException(L10n.current.photoSearchTimeout);
  } on Exception {
    throw ImageQueryException(
      L10n.current.localServerUnreachable(target.url.origin),
    );
  } finally {
    if (client == null) sender.close();
  }
  if (response.statusCode != 200) {
    throw ImageQueryException(
      failedRequestMessage(target, response.statusCode),
    );
  }
  return imageQueryAnswer(response.body);
}
