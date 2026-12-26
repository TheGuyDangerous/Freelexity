import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/web_check/web_check_done.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/web_check/web_check_page.dart';

void main() {
  testWidgets('shows the page and its address above the search', (
    tester,
  ) async {
    final sheet = WebCheckTester(tester);
    await sheet.open();

    expect(find.text('Searching'), findsOneWidget);
    expect(find.text('Just a quick check'), findsOneWidget);
    expect(find.byType(Placeholder), findsOneWidget);
    expect(find.text('www.google.com/sorry/index'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Secure page: www.google.com'),
      findsOneWidget,
    );
    await sheet.close();
  });

  testWidgets('closes by itself with a light tap once solved', (tester) async {
    final haptics = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method.startsWith('Haptic')) haptics.add(call.arguments);
        return null;
      },
    );
    final sheet = WebCheckTester(tester);
    await sheet.open();
    await sheet.wait();
    expect(sheet.isClosed, isFalse);

    sheet.isSolved = true;
    await sheet.wait();
    expect(find.byType(WebCheckDone), findsOneWidget);
    expect(find.text('All set'), findsOneWidget);
    expect(haptics, ['HapticFeedbackType.lightImpact']);

    await tester.pump(const Duration(seconds: 2));
    expect(sheet.isClosed, isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('Cancel leaves the check unsolved', (tester) async {
    final sheet = WebCheckTester(tester);
    await sheet.open();

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(sheet.isClosed, isTrue);
    expect(sheet.check.isSolved, isFalse);
  });

  testWidgets('leads back from a page opened inside the check', (tester) async {
    final sheet = WebCheckTester(tester);
    await sheet.open();
    expect(find.byTooltip('Back to the check'), findsNothing);

    sheet.check.showAddress(
      Uri.parse('https://policies.google.com/terms'),
      isAside: true,
    );
    await tester.pump();
    await tester.tap(find.byTooltip('Back to the check'));

    expect(sheet.timesBack, 1);
    await sheet.close();
  });
}
