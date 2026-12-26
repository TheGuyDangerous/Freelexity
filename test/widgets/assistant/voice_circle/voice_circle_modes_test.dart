import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/assistant/voice_circle/voice_circle_mode.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/assistant/voice_circle_page.dart';

void main() {
  testWidgets('idle: pulses subtly with the blue-white orb', (tester) async {
    await tester.pumpWidget(host(VoiceCircleMode.idle));

    final scales = await sampleScale(tester);

    final range =
        scales.reduce((a, b) => a > b ? a : b) -
        scales.reduce((a, b) => a < b ? a : b);
    expect(range, greaterThan(0.02), reason: 'it pulses');
    expect(range, lessThanOrEqualTo(0.04 + 1e-9), reason: 'subtly');
    expect(orbOf(tester).mode, VoiceCircleMode.idle);
    expect(ripple, findsNothing);
    expect(loader, findsNothing);
    expect(find.bySemanticsLabel('Tap to ask Freelexity'), findsOneWidget);
  });

  testWidgets('processing: shows the circular loader and holds still', (
    tester,
  ) async {
    await tester.pumpWidget(host(VoiceCircleMode.processing));
    final first = scaleOf(tester);
    await tester.pump(const Duration(milliseconds: 700));

    expect(loader, findsOneWidget);
    expect(
      tester.widget<CircularProgressIndicator>(loader).value,
      isNull,
      reason: 'indeterminate spinner',
    );
    expect(scaleOf(tester), first);
    expect(first, 1.0);
    expect(ripple, findsNothing);
    expect(find.bySemanticsLabel(RegExp('^Finding an answer')), findsOneWidget);
  });

  testWidgets('responding: a gentle pulse, livelier than idle', (tester) async {
    await tester.pumpWidget(host(VoiceCircleMode.responding));

    final scales = await sampleScale(tester);

    final range =
        scales.reduce((a, b) => a > b ? a : b) -
        scales.reduce((a, b) => a < b ? a : b);
    expect(range, greaterThan(0.05));
    expect(range, lessThanOrEqualTo(0.1 + 1e-9));
    expect(orbOf(tester).mode, VoiceCircleMode.responding);
    expect(loader, findsNothing);
    expect(ripple, findsNothing);
    expect(
      find.bySemanticsLabel(RegExp('^Speaking the answer')),
      findsOneWidget,
    );
  });
}
