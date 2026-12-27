import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/common/skeleton/shimmer.dart';
import 'package:freelexity/widgets/common/skeleton/shimmer_wave.dart';
import 'package:freelexity/widgets/common/skeleton/skeleton_box.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<Animation<double>> pumpSkeleton(
    WidgetTester tester, {
    bool isActive = true,
    bool isStill = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: isStill),
          child: Shimmer(
            isActive: isActive,
            child: const SkeletonBox(width: 100, height: 20),
          ),
        ),
      ),
    );
    return ShimmerWave.of(tester.element(find.byType(SkeletonBox)));
  }

  testWidgets('moves while something is loading and rests afterwards', (
    tester,
  ) async {
    final wave = await pumpSkeleton(tester);
    await tester.pump(const Duration(milliseconds: 300));
    expect(wave.value, greaterThan(0));

    await pumpSkeleton(tester, isActive: false);
    await tester.pumpAndSettle();
    expect(wave.value, 0);
  });

  testWidgets('stands still with reduced motion', (tester) async {
    final wave = await pumpSkeleton(tester, isStill: true);
    await tester.pumpAndSettle();

    expect(wave.value, 0);
  });

  testWidgets('screen readers do not hear the skeletons', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpSkeleton(tester, isStill: true);

    final skeleton = tester.getSemantics(find.byType(SkeletonBox));
    expect(skeleton.label, isEmpty);
    semantics.dispose();
  });
}
