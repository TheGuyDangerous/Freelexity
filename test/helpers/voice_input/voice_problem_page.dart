import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/search/voice_problem_message.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';

import 'package:freelexity/screens/search/voice/voice_input_status.dart';

Future<int> pumpMessage(
  WidgetTester tester,
  VoiceInputProblem problem, {
  Locale locale = const Locale('en'),
}) async {
  var dismissed = 0;
  await tester.pumpWidget(
    localizedApp(
      locale: locale,
      home: Scaffold(
        body: VoiceProblemMessage(
          problem: problem,
          onDismissed: () => dismissed++,
        ),
      ),
    ),
  );
  await tester.tap(find.byType(IconButton));
  return dismissed;
}
