import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/assistant/voice_circle/voice_circle_mode.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/assistant/assistant_controller_setup.dart';
import '../../helpers/assistant/assistant_overlay.dart';

void main() {
  setUpAssistantOverlay();

  testWidgets('shows the loader and step while finding the answer', (
    tester,
  ) async {
    engine.searchGate = Completer();
    engine.summarizeGate = Completer();
    await showScreen(tester);

    await answer(tester, 'population of Tokyo');

    expect(circleMode(tester), VoiceCircleMode.processing);
    expect(find.byKey(const ValueKey('voice-circle-loader')), findsOneWidget);
    expect(find.text('population of Tokyo'), findsOneWidget);
    expect(find.text('Searching the web…'), findsOneWidget);

    engine.searchGate!.complete(engine.sources);
    await tester.pump();
    await tester.pump();
    expect(find.text('Putting the answer together…'), findsOneWidget);

    engine.summarizeGate!.complete('About 14 million people.');
    await tester.pump();
    await tester.pump();
    expect(circleMode(tester), VoiceCircleMode.responding);
  });

  testWidgets('"Open in app" stops the voice and hands over the answer', (
    tester,
  ) async {
    await showScreen(tester);
    await answer(tester, 'capital of France');

    await tester.tap(find.byKey(const ValueKey('assistant-open-in-app')));
    await tester.pump();

    expect(output.stopCalls, 1);
    expect(opened.single.query, 'capital of France');
    expect(dismissed, 0);
  });

  testWidgets('a source chip opens that source', (tester) async {
    await showScreen(tester);
    await answer(tester, 'capital of France');

    await tester.tap(find.byKey(const ValueKey('assistant-source-0')));
    await tester.pump();

    expect(openedSources.single.url, 'https://en.wikipedia.org/wiki/Paris');
  });
}
