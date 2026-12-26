import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_result.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/settings/search_provider_settings_page.dart';

void main() {
  testWidgets('switching back to Brave asks for the key when there is none', (
    tester,
  ) async {
    final changes = await pumpProviderSettings(
      tester,
      initial: SearchProviderType.google,
    );
    expect(find.byKey(const Key('googleSlowHint')), findsOneWidget);

    await tester.tap(find.text('Brave'));
    await tester.pump();

    expect(changes, [SearchProviderType.brave]);
    expect(find.byKey(const Key('googleSlowHint')), findsNothing);
    expect(
      find.text(
        'Switched to Brave Search. Add your Brave API key above, then save.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('with a saved Brave key the message just confirms', (
    tester,
  ) async {
    await pumpProviderSettings(
      tester,
      initial: SearchProviderType.google,
      hasBraveApiKey: true,
    );

    await tester.tap(find.text('Brave'));
    await tester.pump();

    expect(
      find.text('Switched to Brave Search. Save to apply.'),
      findsOneWidget,
    );
  });
}
