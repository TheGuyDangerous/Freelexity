import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/settings/assistant_choices.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/assistant/assistant_settings_page.dart';
import '../../../helpers/glass/fake_glass.dart';

void main() {
  testWidgets('switches, segments and the slider of iOS save', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final glass = FakeGlass();
    await AssistantSettingsPage().show(tester);
    expect(find.byType(Switch), findsNothing);
    expect(find.byType(Slider), findsNothing);
    expect(glass.look('segments')['titles'], ['Small', 'Medium', 'Large']);
    expect(glass.look('segments')['selected'], 1);

    await glass.change('switch', false);
    await glass.change('switch', false, 1);
    await glass.change('segments', 2);
    await glass.change('slider', {'end': 0.5});
    await tester.pumpAndSettle();

    final saved = await savedAssistantSettings();
    expect(saved.listenOnOpen, isFalse);
    expect(saved.hapticFeedback, isFalse);
    expect(saved.circleSize, AssistantCircleSize.large);
    expect(saved.speechRate, 0.5);
  });
}
