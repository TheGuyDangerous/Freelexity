import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoButton;
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/search/voice/voice_input_status.dart';
import 'package:freelexity/widgets/search/voice_problem_message.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/glass/fake_glass.dart';
import '../../helpers/l10n/l10n.dart';

void main() {
  testWidgets('a problem with the voice is a card of its own', (tester) async {
    FakeGlass();
    var dismissed = 0;
    await tester.pumpWidget(
      localizedApp(
        home: Scaffold(
          body: VoiceProblemMessage(
            problem: VoiceInputProblem.permissionDenied,
            onDismissed: () => dismissed++,
          ),
        ),
      ),
    );

    expect(find.textContaining('microphone is turned off'), findsOneWidget);
    expect(find.text('Open Settings'), findsOneWidget);
    await tester.tap(find.byType(CupertinoButton).first);
    expect(dismissed, 1);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
