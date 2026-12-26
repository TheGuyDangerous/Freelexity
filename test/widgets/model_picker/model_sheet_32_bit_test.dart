import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/model_picker/model_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/app/themed_app.dart';
import '../../helpers/llm/model_picker_page.dart';

void main() {
  testWidgets('a 32-bit phone is not offered a model it cannot run', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    useModelFolder();
    await tester.pumpWidget(
      themedApp(const Scaffold(body: ModelSheet(onDeviceSupported: false))),
    );
    await waitForModelSheet(tester);

    expect(find.byKey(const Key('set-up-onDevice')), findsNothing);
    expect(find.byKey(const Key('set-up-claude')), findsOneWidget);
    expect(find.byKey(const Key('set-up-localServer')), findsOneWidget);
    expect(find.textContaining('A model on this phone'), findsNothing);
  });
}
