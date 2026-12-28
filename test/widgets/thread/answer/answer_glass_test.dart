import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/thread_section.dart';
import 'package:freelexity/services/llm/prompt/cut_off_answer.dart';
import 'package:freelexity/widgets/thread/answer/summary_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app/themed_app.dart';
import '../../../helpers/glass/fake_glass.dart';

void main() {
  testWidgets('reading aloud and Continue are controls of iOS', (tester) async {
    final glass = FakeGlass();
    final spoken = <String>[];
    var continued = 0;
    await tester.pumpWidget(
      themedApp(
        Scaffold(
          body: SummaryCard(
            section: ThreadSection(
              query: 'jaguar',
              summary: withCutOffMark('A big cat.'),
            ),
            isSpeaking: false,
            onRetry: () {},
            onContinue: () => continued++,
            onSpeakPressed: spoken.add,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(glass.look('button')['label'], 'Read aloud');
    expect(glass.look('button', 1)['text'], 'Continue');
    await glass.change('button', null);
    await glass.change('button', null, 1);
    expect(spoken, hasLength(1));
    expect(continued, 1);
  });
}
