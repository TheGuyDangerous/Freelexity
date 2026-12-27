import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/common/glass/glass_switch.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/glass/fake_glass.dart';

void main() {
  late FakeGlass glass;
  setUp(() => glass = FakeGlass());

  Widget page(bool value, ValueChanged<bool> onChanged, {Color? accent}) =>
      MaterialApp(
        theme: ThemeData(colorSchemeSeed: accent),
        themeAnimationDuration: Duration.zero,
        home: Scaffold(
          body: ListView(
            children: [
              GlassSwitch(
                value: value,
                label: 'Images',
                onChanged: onChanged,
                fallback: const Placeholder(),
              ),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      );

  testWidgets('tells iOS about a new value and a new accent colour', (
    tester,
  ) async {
    await tester.pumpWidget(page(false, (_) {}));
    await tester.pump();
    expect(glass.look('switch')['value'], isFalse);
    expect(glass.look('switch')['label'], 'Images');
    final sent = glass.listen('switch');

    await tester.pumpWidget(page(true, (_) {}));
    await tester.pumpWidget(page(true, (_) {}, accent: Colors.red));

    final looks = sent.map((call) => call.arguments as Map<Object?, Object?>);
    expect(looks.map((look) => look['value']), [true, true]);
    expect(looks.first['tint'], isNot(looks.last['tint']));
  });

  testWidgets('a change the app does not take over is taken back', (
    tester,
  ) async {
    final changes = <bool>[];
    await tester.pumpWidget(page(false, changes.add));
    await tester.pump();
    final sent = glass.listen('switch');

    await glass.change('switch', true);
    await tester.pumpWidget(page(false, changes.add));

    expect(changes, [true]);
    expect((sent.single.arguments as Map<Object?, Object?>)['value'], isFalse);
  });

  testWidgets('a list still scrolls when the finger starts on a part', (
    tester,
  ) async {
    await tester.pumpWidget(page(false, (_) {}));
    await tester.pump();

    await tester.drag(find.byType(GlassSwitch), const Offset(0, -200));
    await tester.pump();
    expect(find.byType(GlassSwitch).hitTestable(), findsNothing);
    expect(glass.count('acceptGesture'), 0);
  });

  testWidgets('a tap goes to iOS', (tester) async {
    await tester.pumpWidget(page(false, (_) {}));
    await tester.pump();

    await tester.tap(find.byType(GlassSwitch));
    await tester.pump(const Duration(seconds: 1));
    expect(glass.count('acceptGesture'), 1);
  });
}
