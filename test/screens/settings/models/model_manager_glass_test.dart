import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/glass/fake_glass.dart';
import '../../../helpers/llm/model_manager_page.dart';
import '../../../helpers/llm/model_manager_setup.dart';

void main() {
  testWidgets('all buttons are glass', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final glass = FakeGlass();
    final setup = ModelManagerSetup();
    addTearDown(setup.deleteFiles);
    final controller = setup.createController();
    addTearDown(controller.dispose);
    await showModelManager(tester, controller);

    expect(find.bySubtype<ButtonStyleButton>(), findsNothing);
    expect(glass.look('button')['label'], 'Back');
    expect(glass.look('button', 1)['text'], startsWith('Download'));
  });
}
