import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoActivityIndicator;
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/common/keyboard_dismisser.dart';
import 'package:freelexity/widgets/thread/questions/follow_up_input.dart';
import 'package:freelexity/widgets/thread/questions/glass_send_button.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app/themed_app.dart';
import '../../../helpers/glass/fake_glass.dart';

void main() {
  late FakeGlass glass;
  late TextEditingController controller;
  late List<String> submitted;

  setUp(() {
    glass = FakeGlass();
    controller = TextEditingController();
    addTearDown(controller.dispose);
    submitted = [];
  });

  Future<void> show(WidgetTester tester, {bool isAnswering = false}) =>
      tester.pumpWidget(
        themedApp(
          KeyboardDismisser(
            child: Scaffold(
              body: FollowUpInput(
                controller: controller,
                onSubmitted: submitted.add,
                isAnswering: isAnswering,
              ),
            ),
          ),
        ),
      );

  testWidgets('the send button waits for a question', (tester) async {
    await show(tester);
    await tester.pump();
    expect(glass.look('surface')['radius'], 30);
    expect(glass.look('button')['isEnabled'], isFalse);

    final sent = glass.listen('button');
    await tester.enterText(find.byType(TextField), 'puma');
    await tester.pump();
    final look = sent.last.arguments as Map<Object?, Object?>;
    expect(look['isEnabled'], isTrue);

    await glass.change('button', null);
    expect(submitted, ['puma']);
  });

  testWidgets('pressing send does not close the keyboard first', (
    tester,
  ) async {
    await show(tester);
    await tester.enterText(find.byType(TextField), 'puma');
    await tester.pump();
    await tester.tap(find.byType(GlassSendButton));
    await tester.pump();

    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('a wheel turns while an answer is written', (tester) async {
    await show(tester, isAnswering: true);

    expect(find.byType(CupertinoActivityIndicator), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
