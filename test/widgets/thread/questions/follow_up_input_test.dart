import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/thread/questions/follow_up_input.dart';

import '../../../helpers/l10n/l10n.dart';

void main() {
  late TextEditingController controller;
  late List<String> submitted;

  setUp(() {
    controller = TextEditingController();
    submitted = [];
  });

  tearDown(() => controller.dispose());

  Future<void> pumpInput(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FollowUpInput(
            controller: controller,
            onSubmitted: submitted.add,
          ),
        ),
      ),
    );
  }

  testWidgets('shows the follow-up hint', (tester) async {
    await pumpInput(tester);

    expect(find.text('Ask follow-up...'), findsOneWidget);
  });

  testWidgets('submits the typed text with the send button', (tester) async {
    await pumpInput(tester);

    await tester.enterText(find.byType(TextField), 'And their top speed?');
    await tester.tap(find.byType(IconButton));

    expect(controller.text, 'And their top speed?');
    expect(submitted, ['And their top speed?']);
  });

  testWidgets('submits the typed text from the keyboard', (tester) async {
    await pumpInput(tester);

    await tester.enterText(find.byType(TextField), 'Where do they live?');
    await tester.testTextInput.receiveAction(TextInputAction.done);

    expect(submitted, ['Where do they live?']);
  });

  testWidgets('shows the follow-up hint in Hindi', (tester) async {
    await tester.pumpWidget(
      localizedApp(
        locale: const Locale('hi'),
        home: Scaffold(
          body: FollowUpInput(
            controller: controller,
            onSubmitted: submitted.add,
          ),
        ),
      ),
    );

    expect(find.text('आगे कुछ और पूछें...'), findsOneWidget);
  });
}
