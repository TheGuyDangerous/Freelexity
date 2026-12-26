import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app/small_phones.dart';
import '../../helpers/l10n/l10n.dart';
import '../../helpers/web_check/web_check_page.dart';

void main() {
  for (final phone in [proMax, landscape, small]) {
    for (final textScale in [1.0, 2.0]) {
      testWidgets('fits an ${phone.name} at text size $textScale', (
        tester,
      ) async {
        usePhone(tester, phone);
        tester.platformDispatcher.textScaleFactorTestValue = textScale;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        for (final locale in [const Locale('en'), ...translatedLocales]) {
          final sheet = WebCheckTester(tester);
          await sheet.open(locale: locale);
          final cancel = find.text(
            stringsFor(locale.languageCode).dialogCancel,
          );
          await tester.drag(
            find.byType(CustomScrollView),
            const Offset(0, -900),
          );
          await tester.pump();
          expectInSafeArea(tester, cancel, phone);
          final page = tester.getSize(find.byType(Placeholder));
          expect(page.height, greaterThanOrEqualTo(318));
          await sheet.close();
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('leaves the search in view and room for the page', (
    tester,
  ) async {
    usePhone(tester, proMax);
    final sheet = WebCheckTester(tester);
    await sheet.open();

    expect(tester.getTopLeft(find.byType(BottomSheet)).dy, greaterThan(100));
    expect(tester.getSize(find.byType(Placeholder)).height, greaterThan(480));
    await sheet.close();
  });

  testWidgets('moves above the keyboard', (tester) async {
    usePhone(tester, proMax);
    final sheet = WebCheckTester(tester);
    await sheet.open();
    tester.view.viewInsets = const FakeViewPadding(bottom: 336);
    await tester.pumpAndSettle();

    expect(tester.getRect(find.text('Cancel')).bottom, lessThan(932 - 336));
    await sheet.close();
  });

  testWidgets('appears without motion when motion is reduced', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final sheet = WebCheckTester(tester);
    await sheet.open();
    expect(tester.hasRunningAnimations, isFalse);
    await sheet.close();
  });
}
