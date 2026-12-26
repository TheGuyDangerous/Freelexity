import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/services/search/search_exceptions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/search/search_caller_page.dart';
import '../../../helpers/search/search_service_setup.dart';

void main() {
  for (final failure in [
    null,
    const SearchNetworkException(SearchProviderType.google),
  ]) {
    testWidgets(
      'a search the user left is ${failure == null ? 'not read' : 'silent'}',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final gate = Completer<void>();
        final setup = SearchServiceSetup()
          ..provider.gate = gate
          ..provider.failure = failure;
        final context = await openSearchCaller(tester);

        final search = setup.build().performSearch(context, 'flutter');
        await tester.pump();
        expect(setup.provider.isCancelled(), isFalse);
        await tester.pumpWidget(const SizedBox());
        expect(setup.provider.isCancelled(), isTrue);
        gate.complete();

        expect(await search, isNull);
        expect(setup.scraper.scraped, isEmpty);
        expect(setup.writer.query, isNull);
        expect(setup.errors, isEmpty);
      },
    );
  }
}
