import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/assistant/voice_circle/voice_circle_mode.dart';
import 'package:freelexity/widgets/assistant/voice_circle/voice_orb_painter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/assistant/voice_circle_page.dart';

void main() {
  testWidgets('listening: the wave rises from the bottom and moves', (
    tester,
  ) async {
    await tester.pumpWidget(host(VoiceCircleMode.listening, level: 0.5));
    await tester.pump(const Duration(milliseconds: 60));
    final early = orbOf(tester);
    await tester.pump(const Duration(milliseconds: 600));
    final risen = orbOf(tester);

    expect(early.mode, VoiceCircleMode.listening);
    expect(early.waterLevel, lessThan(risen.waterLevel));
    expect(risen.waterLevel, greaterThan(0.3));
    expect(risen.phase, isNot(early.phase), reason: 'the wave flows');
    expect(VoiceOrbPainter.waveColors, [const Color(0xFF0066FF), Colors.white]);
    expect(scaleOf(tester), 1.0, reason: 'no pulse while listening');
    expect(loader, findsNothing);
    expect(find.bySemanticsLabel(RegExp('^Listening')), findsOneWidget);
  });

  testWidgets('listening: the ripple and wave follow the input level', (
    tester,
  ) async {
    await tester.pumpWidget(host(VoiceCircleMode.listening, level: 0));
    await tester.pump(const Duration(milliseconds: 700));
    final quiet = rippleOf(tester);
    final quietOrb = orbOf(tester);

    await tester.pumpWidget(host(VoiceCircleMode.listening, level: 1));
    await tester.pump(const Duration(milliseconds: 100));
    final loud = rippleOf(tester);
    final loudOrb = orbOf(tester);

    expect(quiet.level, 0);
    expect(loud.level, closeTo(1, 1e-6));
    expect(loud.haloScale, greaterThan(quiet.haloScale));
    expect(loudOrb.waveAmplitude, greaterThan(quietOrb.waveAmplitude));
    expect(loudOrb.waterLevel, greaterThan(quietOrb.waterLevel));
  });
}
