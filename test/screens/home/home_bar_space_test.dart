import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/history/search_history.dart';
import 'package:freelexity/widgets/common/glass/native_part.dart';
import 'package:freelexity/widgets/home/home_navigation_bar.dart';
import 'package:freelexity/widgets/library/message/library_message_button.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app/fake_phone.dart';
import '../../helpers/glass/fake_glass.dart';

void main() {
  late FakeGlass glass;
  setUp(() => glass = FakeGlass());

  double barTop(WidgetTester tester) =>
      tester.getRect(find.byType(HomeNavigationBar)).top;

  Future<FakePhone> open(
    WidgetTester tester, {
    required int tab,
    Map<String, Object> settings = const {},
  }) async {
    final phone = FakePhone(tester, settings: settings);
    tester.view
      ..padding = const FakeViewPadding(bottom: 34)
      ..viewPadding = const FakeViewPadding(bottom: 34);
    await phone.openApp();
    await glass.change('tabs', tab);
    await phone.settle();
    return phone;
  }

  Future<void> expectEndAboveBar(WidgetTester tester, Finder list) async {
    expect(tester.getRect(list).bottom, 932);
    await tester.drag(list, const Offset(0, -9000));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
  }

  testWidgets('the last search can be scrolled above the tabs', (tester) async {
    final phone = await open(
      tester,
      tab: 1,
      settings: {
        SearchHistory.prefsKey: [
          for (var i = 0; i < 20; i++)
            '{"query":"question $i","timestamp":"2026-01-${31 - i}T10:00:00"}',
        ],
      },
    );

    await expectEndAboveBar(tester, find.byType(ListView));
    final last = tester.getRect(find.text('question 19'));
    expect(last.bottom, lessThan(barTop(tester)));
    await phone.closeApp();
  });

  testWidgets('the end of the settings can be scrolled above the tabs', (
    tester,
  ) async {
    final phone = await open(tester, tab: 2);

    await expectEndAboveBar(tester, find.byType(SingleChildScrollView).last);
    final last = tester.getRect(find.byType(ListTile).last);
    expect(last.bottom, lessThan(barTop(tester)));

    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, 9000),
    );
    await phone.closeApp();
  });

  testWidgets('the message of an empty library is above the tabs', (
    tester,
  ) async {
    final phone = await open(tester, tab: 1);

    final button = tester.getRect(find.byType(LibraryMessageButton));
    expect(button.bottom, lessThan(barTop(tester)));
    await phone.closeApp();
  });

  testWidgets('the box for the question stays above tabs and keyboard', (
    tester,
  ) async {
    final phone = await open(tester, tab: 0);
    final field = find.byType(TextField);
    final tabs = find.byWidgetPredicate(
      (widget) => widget is NativePart && widget.type == 'tabs',
    );
    expect(tester.getRect(field).bottom, lessThan(barTop(tester)));

    await phone.openKeyboard(field);
    expect(phone.isInView(field), isTrue);
    expect(tabs, findsNothing);

    phone.tester.testTextInput.hide();
    await phone.settle();
    expect(tabs, findsOneWidget);
    await phone.closeApp();
  });
}
