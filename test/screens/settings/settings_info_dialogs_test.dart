import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n/l10n.dart';
import '../../helpers/settings/settings_page.dart';

void main() {
  testWidgets('explains Whisper in a Hindi dialog', (tester) async {
    SharedPreferences.setMockInitialValues({'groqApiKey': 'gsk'});
    await pumpSettings(tester, locale: const Locale('hi'));
    await openInfoOf(tester, 'OpenAI Whisper मॉडल इस्तेमाल करें');

    expect(find.text('OpenAI Whisper मॉडल'), findsOneWidget);
    expect(
      find.text(stringsFor('hi').settingsWhisperDialogBody),
      findsOneWidget,
    );
    await tester.tap(find.text('बंद करें'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('says in Hindi that images come from either provider', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
    final strings = stringsFor('hi');
    await pumpSettings(tester, locale: const Locale('hi'));
    await openInfoOf(tester, strings.settingsImageSearch);

    expect(find.text(strings.settingsImageSearchDialogBody), findsOneWidget);
    expect(find.textContaining('(Brave या Google)'), findsOneWidget);
  });
}
