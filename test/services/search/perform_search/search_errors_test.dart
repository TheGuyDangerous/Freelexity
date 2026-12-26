import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/search/search_caller_page.dart';
import '../../../helpers/search/search_service_setup.dart';

void main() {
  testWidgets('an unexpected error ends the search and says so', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final setup = SearchServiceSetup()..provider.failure = StateError('broken');
    final service = setup.build();
    final context = await openSearchCaller(tester);

    expect(await service.performSearch(context, 'flutter'), isNull);
    expect(setup.errors, [L10n.current.searchConnectionError]);
    expect(await service.searchImages('flutter'), isEmpty);
  });
}
