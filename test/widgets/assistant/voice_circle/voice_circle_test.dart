import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/assistant/voice_circle/voice_circle.dart';
import 'package:freelexity/widgets/assistant/voice_circle/voice_circle_mode.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/assistant/voice_circle_page.dart';
import '../../../helpers/l10n/l10n.dart';

void main() {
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
