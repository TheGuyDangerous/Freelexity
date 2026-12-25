import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/search/search_bar.dart';
import 'package:iconsax/iconsax.dart';

import '../../helpers/l10n.dart';

void main() {
  late TextEditingController controller;
  late int micPresses;
  late List<String> submitted;
  late List<String> typed;

  setUp(() {
    controller = TextEditingController();
    micPresses = 0;
    submitted = [];
    typed = [];
  });

  tearDown(() => controller.dispose());

  Future<void> pumpBar(
    WidgetTester tester, {
    bool isListening = false,
    bool isProcessingVoice = false,
    bool useWhisperModel = false,
    double width = 400,
    Locale locale = const Locale('en'),
  }) =>
      tester.pumpWidget(localizedApp(
        locale: locale,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              child: CustomSearchBar(
                controller: controller,
                isListening: isListening,
                isProcessingVoice: isProcessingVoice,
                useWhisperModel: useWhisperModel,
                onSubmitted: submitted.add,
                onListenPressed: () => micPresses++,
                onChanged: typed.add,
              ),
            ),
          ),
        ),
      ));

  final stop = find.byIcon(Iconsax.stop_circle);
  final send = find.byIcon(Iconsax.send_1);
  final microphone = find.byIcon(Iconsax.microphone);

  testWidgets('shows the microphone when there is nothing to send',
      (tester) async {
    await pumpBar(tester);
    expect(microphone, findsOneWidget);
    expect(stop, findsNothing);
    expect(send, findsNothing);

    await tester.tap(microphone);
    expect(micPresses, 1);

    await pumpBar(tester, useWhisperModel: true);
    expect(find.byIcon(Iconsax.microphone_2), findsOneWidget);
  });

  testWidgets('keeps the stop button when the first words appear',
      (tester) async {
    await pumpBar(tester, isListening: true);
    expect(stop, findsOneWidget);
    expect(send, findsNothing);

    controller.text = 'who';
    await tester.pump();
    expect(stop, findsOneWidget);
    expect(send, findsOneWidget);

    await tester.tap(stop);
    expect(micPresses, 1);
    expect(submitted, isEmpty);
    await tester.tap(send);
    expect(submitted, ['who']);
  });

  testWidgets('both buttons fit on the narrowest phone', (tester) async {
    controller.text = 'who owns antarctica and why is it so cold there';
    await pumpBar(tester, isListening: true, width: 288);

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(TextField)).width, greaterThan(120));
  });

  testWidgets('shows progress instead of the microphone while transcribing',
      (tester) async {
    await pumpBar(tester, isProcessingVoice: true);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(microphone, findsNothing);
    expect(stop, findsNothing);
  });

  testWidgets('only typing counts as a change by the user', (tester) async {
    await pumpBar(tester);
    controller.text = 'spoken';
    await tester.pump();
    expect(typed, isEmpty);

    await tester.enterText(find.byType(TextField), 'typed');
    expect(typed, ['typed']);
  });

  testWidgets('return adds a line instead of searching', (tester) async {
    await pumpBar(tester);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.textInputAction, TextInputAction.newline);

    await tester.enterText(find.byType(TextField), 'one\ntwo');
    expect(controller.text, 'one\ntwo');
    expect(submitted, isEmpty);
  });

  testWidgets('asks for a question in English', (tester) async {
    await pumpBar(tester);

    expect(find.text('Ask anything...'), findsOneWidget);
  });

  testWidgets('asks for a question in the app language', (tester) async {
    for (final (language, hint) in [
      ('es', 'Pregunta lo que quieras...'),
      ('fr', 'Posez votre question...'),
      ('hi', 'कुछ भी पूछें...'),
    ]) {
      await pumpBar(tester, locale: Locale(language));

      expect(find.text(hint), findsOneWidget, reason: language);
    }
  });

  testWidgets('names its buttons in the app language', (tester) async {
    await pumpBar(tester, locale: const Locale('es'));
    expect(find.byTooltip('Buscar por voz'), findsOneWidget);

    await pumpBar(tester, locale: const Locale('es'), isListening: true);
    expect(find.byTooltip('Dejar de escuchar'), findsOneWidget);

    controller.text = 'quién';
    await tester.pump();
    expect(find.byTooltip('Buscar'), findsOneWidget);

    controller.clear();
    await pumpBar(tester, locale: const Locale('es'), isProcessingVoice: true);
    expect(
        find.bySemanticsLabel('Convirtiendo la voz en texto'), findsOneWidget);
  });
}
