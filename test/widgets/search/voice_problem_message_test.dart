import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/search/voice_problem_message.dart';

import '../../helpers/l10n/l10n.dart';
import '../../helpers/voice_input/voice_problem_page.dart';

import 'package:freelexity/screens/search/voice/voice_input_status.dart';

void main() {
  testWidgets('says what went wrong and can be dismissed', (tester) async {
    final dismissed = await pumpMessage(tester, VoiceInputProblem.nothingHeard);

    expect(
      find.text('Did not hear anything. Tap the microphone to try again.'),
      findsOneWidget,
    );
    expect(find.byTooltip('Dismiss'), findsOneWidget);
    expect(dismissed, 1);
  });

  for (final locale in translatedLocales) {
    testWidgets('explains every problem in ${locale.languageCode}', (
      tester,
    ) async {
      final strings = stringsFor(locale.languageCode);
      for (final problem in VoiceInputProblem.values) {
        await pumpMessage(tester, problem, locale: locale);

        final text = VoiceProblemMessage.textFor(problem, strings);
        expect(find.text(text), findsOneWidget, reason: '$problem');
        expect(
          text,
          isNot(VoiceProblemMessage.textFor(problem, stringsFor('en'))),
          reason: '$problem is still in English',
        );
      }
      expect(find.byTooltip(strings.messageDismiss), findsOneWidget);
    });
  }

  test('names the app in the permission message', () {
    expect(
      VoiceProblemMessage.textFor(
        VoiceInputProblem.permissionDenied,
        stringsFor('hi'),
      ),
      startsWith('Freelexity के लिए माइक्रोफ़ोन बंद है।'),
    );
  });
}
