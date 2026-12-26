import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/assistant/voice_circle/voice_circle.dart';
import 'package:freelexity/widgets/assistant/voice_circle/voice_circle_mode.dart';
import 'package:freelexity/widgets/assistant/voice_circle/voice_orb_painter.dart';
import 'package:freelexity/widgets/assistant/voice_circle/voice_ripple_painter.dart';
import 'package:material_ui/material_ui.dart';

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
            .widget<CustomPaint>(find.byKey(const ValueKey('voice-circle-orb')))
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
