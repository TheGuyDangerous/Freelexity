import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_search_service.dart';
import '../helpers/small_phones.dart';
import '../helpers/themed_app.dart';

final ambiguousJaguar = MockClient((request) async {
  final wantsOptions = request.body.contains('You are a Disambiguation Agent');
  return http.Response(
    jsonEncode({
      'choices': [
        {
          'message': {
            'content': jsonEncode(
              wantsOptions
                  ? [
                      for (var i = 1; i <= 5; i++)
                        {
                          'displayText':
                              'Meaning $i of the word jaguar, with a '
                              'title of about two lines',
                          'description': 'A longer description of it. ' * 4,
                        },
                    ]
                  : {
                      'isAmbiguous': true,
                      'confidenceScore': 1.0,
                      'ambiguityType': 'homonym',
                    },
            ),
          },
        },
      ],
    }),
    200,
  );
});

void main() {
  for (final phone in [proMax, small, landscape]) {
    testWidgets('every meaning of a query can be chosen on an ${phone.name}', (
      tester,
    ) async {
      usePhone(tester, phone);
      SharedPreferences.setMockInitialValues({'groqApiKey': 'key'});
      final service = FakeSearchService();
      await http.runWithClient(() async {
        await tester.pumpWidget(
          themedApp(
            ThreadLoadingScreen(query: 'jaguar', searchService: service),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }, () => ambiguousJaguar);

      expect(find.text('Clarify Your Search'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final last = find.text('Continue with original search');
      await tester.ensureVisible(last);
      await tester.pumpAndSettle();
      expectInSafeArea(tester, last, phone);
      await tester.tap(last);
      await tester.pump();
      expect(service.queries, ['jaguar']);
    });
  }
}
