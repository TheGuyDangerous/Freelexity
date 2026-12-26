import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/search/search_bar_page.dart';

void main() {
  testWidgets('shows the microphone when there is nothing to send', (
    tester,
  ) async {
    final bar = SearchBarPage(tester);
    await bar.show();
    expect(SearchBarPage.microphone, findsOneWidget);
    expect(SearchBarPage.stop, findsNothing);
    expect(SearchBarPage.send, findsNothing);

    await tester.tap(SearchBarPage.microphone);
    expect(bar.micPresses, 1);

    await bar.show(useWhisperModel: true);
    expect(find.byIcon(Iconsax.microphone_2), findsOneWidget);
  });

  testWidgets('keeps the stop button when the first words appear', (
    tester,
  ) async {
    final bar = SearchBarPage(tester);
    await bar.show(isListening: true);
    expect(SearchBarPage.stop, findsOneWidget);
    expect(SearchBarPage.send, findsNothing);

    bar.controller.text = 'who';
    await tester.pump();
    expect(SearchBarPage.stop, findsOneWidget);
    expect(SearchBarPage.send, findsOneWidget);

    await tester.tap(SearchBarPage.stop);
    expect(bar.micPresses, 1);
    expect(bar.submitted, isEmpty);
    await tester.tap(SearchBarPage.send);
    expect(bar.submitted, ['who']);
  });

  testWidgets('both buttons fit on the narrowest phone', (tester) async {
    final bar = SearchBarPage(tester);
    bar.controller.text = 'who owns antarctica and why is it so cold there';
    await bar.show(isListening: true, width: 288);

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(TextField)).width, greaterThan(120));
  });

  testWidgets('shows progress instead of the microphone while transcribing', (
    tester,
  ) async {
    final bar = SearchBarPage(tester);
    await bar.show(isProcessingVoice: true);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(SearchBarPage.microphone, findsNothing);
    expect(SearchBarPage.stop, findsNothing);
  });

  testWidgets('only typing counts as a change by the user', (tester) async {
    final bar = SearchBarPage(tester);
    await bar.show();
    bar.controller.text = 'spoken';
    await tester.pump();
    expect(bar.typed, isEmpty);

    await tester.enterText(find.byType(TextField), 'typed');
    expect(bar.typed, ['typed']);
  });

  testWidgets('return adds a line instead of searching', (tester) async {
    final bar = SearchBarPage(tester);
    await bar.show();
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.textInputAction, TextInputAction.newline);

    await tester.enterText(find.byType(TextField), 'one\ntwo');
    expect(bar.controller.text, 'one\ntwo');
    expect(bar.submitted, isEmpty);
  });
}
