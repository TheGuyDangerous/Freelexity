import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/search/timeout_cases.dart';

import 'package:freelexity/services/search/search_exceptions.dart';

void main() {
  setUp(
    () => SharedPreferences.setMockInitialValues({
      'braveApiKey': 'key',
      'groqApiKey': 'key',
    }),
  );

  for (final (name, seconds, request) in timeoutCases) {
    test('$name ends after $seconds seconds without an answer', () {
      fakeAsync((async) {
        var sent = false;
        var ended = false;
        http.runWithClient(
          () async {
            try {
              await request();
            } catch (_) {}
            ended = true;
          },
          () => MockClient((_) {
            sent = true;
            return Completer<http.Response>().future;
          }),
        );
        async.elapse(Duration(seconds: seconds - 1));
        expect(sent, isTrue);
        expect(ended, isFalse);

        async.elapse(const Duration(seconds: 2));
        expect(ended, isTrue);
      });
    });
  }

  for (final (name, search) in retryCases) {
    test('repeating a $name request does not extend the 15 seconds', () {
      fakeAsync((async) {
        var requests = 0;
        Object? error;
        search(
          MockClient((_) async {
            requests++;
            await Future<void>.delayed(const Duration(seconds: 6));
            throw http.ClientException('connection lost');
          }),
        ).then(
          (_) {},
          onError: (Object e) {
            error = e;
          },
        );

        async.elapse(const Duration(seconds: 14));
        expect(error, isNull);
        async.elapse(const Duration(seconds: 2));
        expect(error, isA<SearchNetworkException>());

        async.elapse(const Duration(minutes: 1));
        expect(requests, 2);
      });
    });
  }
}
