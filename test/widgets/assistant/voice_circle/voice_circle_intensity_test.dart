import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/assistant/voice_circle/voice_circle.dart';
import 'package:freelexity/widgets/assistant/voice_circle/voice_circle_mode.dart';

import '../../../helpers/assistant/voice_circle_page.dart';

void main() {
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
    expect(VoiceCircle.pulseScale(VoiceCircleMode.idle, 0, intensity: 0), 1.0);
    expect(
      VoiceCircle.pulseScale(VoiceCircleMode.responding, 1, intensity: 0.5),
      closeTo(1.025, 1e-9),
    );
  });
}
