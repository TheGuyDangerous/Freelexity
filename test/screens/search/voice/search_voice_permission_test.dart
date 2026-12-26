import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';

import '../../../helpers/app/fake_phone.dart';

void main() {
  for (final useWhisper in [false, true]) {
    testWidgets('without the permission it says what to do '
        '(${useWhisper ? 'Whisper' : 'phone recogniser'})', (tester) async {
      final phone = FakePhone(
        tester,
        settings: {'useWhisperModel': useWhisper, 'groqApiKey': 'gsk'},
      )..micAllowed = false;
      await phone.openApp();
      await tester.tap(
        useWhisper
            ? find.byIcon(Iconsax.microphone_2)
            : find.byIcon(Iconsax.microphone),
      );
      await phone.settle();

      expect(phone.micOn, isFalse);
      expect(find.byIcon(Iconsax.stop_circle), findsNothing);
      expect(find.textContaining('microphone is turned off'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await phone.closeApp();
    });
  }
}
