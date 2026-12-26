import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/search/search_caller_page.dart';
import '../../../helpers/search/search_service_setup.dart';

void main() {
  testWidgets('a search the user left is not read', (tester) async {
    final gate = Completer<void>();
    final setup = SearchServiceSetup()..provider.gate = gate;
    final context = await openSearchCaller(tester);

    final search = setup.build().performSearch(context, 'flutter');
    expect(setup.provider.isCancelled(), isFalse);
    await tester.pumpWidget(const SizedBox());
    expect(setup.provider.isCancelled(), isTrue);
    gate.complete();

    expect(await search, isNull);
    expect(setup.scraper.scraped, isEmpty);
    expect(setup.groq.query, isNull);
  });
}
