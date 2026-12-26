import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/google/google_fixture.dart';
import '../../../helpers/search/search_caller_page.dart';
import '../../../helpers/search/search_service_setup.dart';

import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/services/search/search_exceptions.dart';

void main() {
  late SearchServiceSetup setup;

  setUp(() => setup = SearchServiceSetup());

  testWidgets('a Google CAPTCHA closes only the loading screen, with a '
      'clear message', (tester) async {
    SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
    setup.googlePage = fixture('captcha.html');
    setup.googleStatus = 429;
    final context = await openSearchCaller(tester);

    final result = await searchFromCaller(tester, setup.build(), context);

    expect(result, isNull);
    expectBackHome();
    expect(setup.errors, [
      const SearchBlockedException(
        SearchProviderType.google,
        SearchBlockReason.captcha,
      ).userMessage,
    ]);
  });

  testWidgets('the enable-JavaScript page Google serves today does the same', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
    setup.googlePage = fixture('enable_javascript.html');
    final context = await openSearchCaller(tester);

    final result = await searchFromCaller(tester, setup.build(), context);

    expect(result, isNull);
    expectBackHome();
    expect(setup.errors.single, contains('full web browsers'));
  });
}
