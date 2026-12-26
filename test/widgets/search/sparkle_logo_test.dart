import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/search/sparkle_logo.dart';

void main() {
  Future<void> pumpLogo(WidgetTester tester, {double? size}) {
    return tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: size == null
              ? const SparkleLogo(color: Colors.amber)
              : SparkleLogo(size: size, color: Colors.amber),
        ),
      ),
    );
  }

  Finder logoPart(Type type) {
    return find.descendant(
      of: find.byType(SparkleLogo),
      matching: find.byType(type),
    );
  }

  double scale(WidgetTester tester) {
    // The x-axis scale; Transform.scale leaves the z axis at 1.
    return tester.widget<Transform>(logoPart(Transform)).transform.storage[0];
  }

  double opacity(WidgetTester tester) =>
      tester.widget<Opacity>(logoPart(Opacity)).opacity;

  testWidgets('is 48 pixels square unless told otherwise', (tester) async {
    await pumpLogo(tester);
    expect(
      tester.widget<CustomPaint>(logoPart(CustomPaint)).size,
      const Size(48, 48),
    );

    await pumpLogo(tester, size: 64);
    expect(
      tester.widget<CustomPaint>(logoPart(CustomPaint)).size,
      const Size(64, 64),
    );
  });

  testWidgets('paints three sparkles in the given color', (tester) async {
    await pumpLogo(tester);

    expect(
      logoPart(CustomPaint),
      paints
        ..path(color: Colors.amber, style: PaintingStyle.fill)
        ..path(color: Colors.amber, style: PaintingStyle.fill)
        ..path(color: Colors.amber, style: PaintingStyle.fill),
    );
  });

  testWidgets('pulses in size and opacity, back and forth', (tester) async {
    await pumpLogo(tester);
    expect(scale(tester), closeTo(0.95, 1e-6));
    expect(opacity(tester), closeTo(0.8, 1e-6));

    await tester.pump(const Duration(seconds: 1));
    expect(scale(tester), closeTo(1.0, 1e-6));
    expect(opacity(tester), closeTo(0.9, 1e-6));

    await tester.pump(const Duration(seconds: 1));
    expect(scale(tester), closeTo(1.05, 1e-6));
    expect(opacity(tester), closeTo(1.0, 1e-6));

    await tester.pump(const Duration(seconds: 1));
    expect(scale(tester), closeTo(1.0, 1e-6));

    await tester.pump(const Duration(seconds: 1));
    expect(scale(tester), closeTo(0.95, 1e-6));
  });

  testWidgets('stops animating once removed', (tester) async {
    await pumpLogo(tester);
    expect(tester.binding.transientCallbackCount, 1);

    await tester.pumpWidget(const SizedBox());

    expect(tester.binding.transientCallbackCount, 0);
  });
}
