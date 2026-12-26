import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';

import '../../../helpers/app/fake_phone.dart';

void main() {
  testWidgets('without the permission it says what to do', (tester) async {
    final phone = FakePhone(tester)..micAllowed = false;
    await phone.openApp();
    await tester.tap(find.byIcon(Iconsax.microphone));
    await phone.settle();

    expect(phone.micOn, isFalse);
    expect(find.byIcon(Iconsax.stop_circle), findsNothing);
    expect(find.textContaining('microphone is turned off'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await phone.closeApp();
  });
}
