import 'package:freelexity/widgets/assistant/voice_circle_mode.dart';
import 'package:freelexity/widgets/assistant/voice_orb_painter.dart';
import 'package:freelexity/widgets/assistant/voice_ripple_painter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/assistant/voice_circle.dart';

import '../../helpers/l10n.dart';

void main() {
  Widget host(
    VoiceCircleMode mode, {
    double level = 0,
    double intensity = 1,
    double size = VoiceCircle.defaultSize,
    VoidCallback? onTap,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: VoiceCircle(
            mode: mode,
            level: level,
            intensity: intensity,
            size: size,
            onTap: onTap,
          ),
        ),
      ),
    );
  }

  final ring = find.byKey(const ValueKey('voice-circle-ring'));
  final ripple = find.byKey(const ValueKey('voice-circle-ripple'));
  final loader = find.byKey(const ValueKey('voice-circle-loader'));

  double scaleOf(WidgetTester tester) => tester
      .widget<Transform>(find.byKey(const ValueKey('voice-circle-pulse')))
      .transform
      .entry(0, 0);

  VoiceOrbPainter orbOf(WidgetTester tester) =>
      tester
              .widget<CustomPaint>(
                find.byKey(const ValueKey('voice-circle-orb')),
              )
              .painter!
          as VoiceOrbPainter;

  VoiceRipplePainter rippleOf(WidgetTester tester) =>
      tester.widget<CustomPaint>(ripple).painter! as VoiceRipplePainter;

  Future<List<double>> sampleScale(WidgetTester tester) async {
    final scales = <double>[];
    for (var i = 0; i < 14; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      scales.add(scaleOf(tester));
    }
    return scales;
  }

  testWidgets('is a 120dp circle with a black ring at 80% opacity', (
    tester,
  ) async {
    await tester.pumpWidget(host(VoiceCircleMode.idle));

    expect(tester.getSize(ring), const Size(120, 120));
    final decoration =
        tester.widget<Container>(ring).decoration! as BoxDecoration;
    expect(decoration.shape, BoxShape.circle);
    expect(decoration.color, const Color(0xCC000000));
    expect(decoration.color!.a, closeTo(0.8, 0.001));
    expect(decoration.boxShadow, isNotEmpty, reason: 'subtle elevation');
  });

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

  testWidgets('switching modes swaps the visuals', (tester) async {
    await tester.pumpWidget(host(VoiceCircleMode.listening, level: 0.4));
    await tester.pump(const Duration(milliseconds: 100));
    expect(ripple, findsOneWidget);

    await tester.pumpWidget(host(VoiceCircleMode.processing));
    await tester.pump();
    expect(ripple, findsNothing);
    expect(loader, findsOneWidget);

    await tester.pumpWidget(host(VoiceCircleMode.listening, level: 0.4));
    await tester.pump(const Duration(milliseconds: 16));
    expect(
      orbOf(tester).waterLevel,
      lessThan(0.1),
      reason: 'the wave starts from the bottom again',
    );
  });

  group('animation intensity', () {
    testWidgets('off: holds still in every mode', (tester) async {
      for (final mode in [
        VoiceCircleMode.idle,
        VoiceCircleMode.listening,
        VoiceCircleMode.responding,
      ]) {
        await tester.pumpWidget(host(mode, level: 1, intensity: 0));

        expect(await sampleScale(tester), everyElement(1.0), reason: '$mode');
        expect(orbOf(tester).phase, 0, reason: 'no moving wave in $mode');
        expect(orbOf(tester).level, 0, reason: 'no level ripple in $mode');
      }
    });

    testWidgets('lively: pulses more than normal', (tester) async {
      await tester.pumpWidget(host(VoiceCircleMode.idle, intensity: 1));
      final normal = await sampleScale(tester);
      await tester.pumpWidget(host(VoiceCircleMode.idle, intensity: 1.5));
      final lively = await sampleScale(tester);

      double range(List<double> values) =>
          values.reduce((a, b) => a > b ? a : b) -
          values.reduce((a, b) => a < b ? a : b);
      expect(range(lively), greaterThan(range(normal) * 1.3));
    });

    test('scales the pulse', () {
      expect(VoiceCircle.pulseScale(VoiceCircleMode.idle, 0), 0.96);
      expect(
        VoiceCircle.pulseScale(VoiceCircleMode.idle, 0, intensity: 0),
        1.0,
      );
      expect(
        VoiceCircle.pulseScale(VoiceCircleMode.responding, 1, intensity: 0.5),
        closeTo(1.025, 1e-9),
      );
    });
  });

  testWidgets('can be drawn larger', (tester) async {
    await tester.pumpWidget(host(VoiceCircleMode.idle, size: 148));

    expect(tester.getSize(ring), const Size(148, 148));
  });

  testWidgets('taps reach the callback', (tester) async {
    var taps = 0;
    await tester.pumpWidget(host(VoiceCircleMode.idle, onTap: () => taps++));

    await tester.tap(find.byType(VoiceCircle));

    expect(taps, 1);
  });

  group('painters', () {
    test('repaint only when something changed', () {
      VoiceOrbPainter orb({double phase = 0}) => VoiceOrbPainter(
        mode: VoiceCircleMode.listening,
        phase: phase,
        rise: 1,
        level: 0.2,
      );

      expect(orb().shouldRepaint(orb()), isFalse);
      expect(orb(phase: 0.3).shouldRepaint(orb()), isTrue);
      expect(
        VoiceRipplePainter(
          level: 0.2,
          progress: 0.1,
        ).shouldRepaint(VoiceRipplePainter(level: 0.2, progress: 0.1)),
        isFalse,
      );
      expect(
        VoiceRipplePainter(
          level: 0.9,
          progress: 0.1,
        ).shouldRepaint(VoiceRipplePainter(level: 0.2, progress: 0.1)),
        isTrue,
      );
    });
  });

  testWidgets('tells screen readers what a tap does in French', (tester) async {
    for (final (mode, label) in [
      (VoiceCircleMode.idle, 'Touchez pour interroger Freelexity'),
      (
        VoiceCircleMode.listening,
        'Écoute en cours. Touchez quand vous avez terminé.',
      ),
      (
        VoiceCircleMode.processing,
        "Recherche d'une réponse. Touchez pour annuler.",
      ),
      (
        VoiceCircleMode.responding,
        'Lecture de la réponse. Touchez pour arrêter.',
      ),
    ]) {
      await tester.pumpWidget(
        localizedApp(
          locale: const Locale('fr'),
          home: Scaffold(
            body: Center(
              child: VoiceCircle(mode: mode, onTap: () {}),
            ),
          ),
        ),
      );

      expect(find.bySemanticsLabel(label), findsOneWidget, reason: '$mode');
    }
    await tester.pumpWidget(const SizedBox());
  });
}
