import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/widgets/model_picker/model_button.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/app/fake_phone.dart';
import '../../helpers/app/small_phones.dart';
import '../../helpers/l10n/l10n.dart';
import '../../helpers/llm/fake_claude.dart';
import '../../helpers/llm/model_picker_page.dart';

const _claude = {LlmSettingsStore.providerKey: 'claude'};

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(_claude);
    saveClaudeKey();
  });

  testWidgets('is read out as a button that changes the model', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpModelButton(tester);

    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('Answers by Opus 5.5'))),
      isSemantics(isButton: true, hasTapAction: true),
    );
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    semantics.dispose();
  });

  for (final locale in [const Locale('en'), ...translatedLocales]) {
    testWidgets('fits a small phone with large text in $locale', (
      tester,
    ) async {
      usePhone(tester, small);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpModelButton(tester, locale: locale);
      await openModelSheet(tester);
      expect(find.text('Haiku 5.5'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('sits beside the microphone and leaves room for Stop', (
    tester,
  ) async {
    final phone = FakePhone(tester, settings: _claude);
    await phone.openApp(screen: const Size(320, 568));
    final button = find.byType(ModelButton);
    final mic = find.byIcon(Iconsax.microphone);
    expect(
      tester.getRect(button).right,
      lessThanOrEqualTo(tester.getRect(mic).left),
    );
    expect(
      tester.getRect(find.text('Opus 5.5')).left,
      tester.getRect(find.byType(EditableText)).left,
    );

    await tester.tap(mic);
    await phone.settle();
    expect(find.byIcon(Iconsax.stop_circle), findsOneWidget);
    expect(button, findsOneWidget);
    await phone.closeApp();
  });
}
