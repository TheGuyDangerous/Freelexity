import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/llm/chosen_model.dart';
import '../../../helpers/thread/fake_search_service.dart';
import '../../../helpers/thread/live_thread.dart';

void main() {
  testWidgets('a question reaches the history once it is answered', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(chosenModel);
    mockTtsChannel();
    final service = FakeSearchService();
    final prefs = await SharedPreferences.getInstance();
    IconButton save() => tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Iconsax.document_download),
    );

    await openLiveThread(tester, service);
    await settleThread(tester);
    expect(prefs.getStringList('search_history'), isNull);
    expect(save().onPressed, isNull);

    service.answer('jaguar');
    await settleThread(tester);
    final history = prefs.getStringList('search_history')!;
    expect(
      jsonDecode(history.single),
      containsPair('summary', 'Answer to jaguar'),
    );
    expect(save().onPressed, isNotNull);
    await closeThread(tester);
  });
}
