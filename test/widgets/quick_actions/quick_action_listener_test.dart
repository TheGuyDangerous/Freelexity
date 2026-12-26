import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/quick_actions/quick_action_router.dart';
import 'package:freelexity/widgets/quick_actions/quick_action_listener.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/home_widget/quick_action_page.dart';
import '../../helpers/photo/fake_image_search.dart';

void main() {
  setUpQuickActionPage();

  testWidgets('focuses the search field for the search action', (tester) async {
    await pumpSearch(tester, imageSearch: fakeImageSearch());
    expect(focusNode.hasFocus, isFalse);

    await send(tester, QuickAction.search);

    expect(focusNode.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
    expect(voiceStarts, isEmpty);
  });

  testWidgets('starts voice input for the voice action', (tester) async {
    await pumpSearch(tester, imageSearch: fakeImageSearch());

    await send(tester, QuickAction.voice);

    expect(voiceStarts, ['voice']);
    expect(focusNode.hasFocus, isFalse);
  });

  testWidgets('does nothing outside a QuickActionHost', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QuickActionListener(
            onFocusSearch: focusNode.requestFocus,
            onStartVoice: () => voiceStarts.add('voice'),
            onQuery: queries.add,
            child: TextField(focusNode: focusNode),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(focusNode.hasFocus, isFalse);
  });
}
