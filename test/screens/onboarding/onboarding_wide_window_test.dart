import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/screens/onboarding/onboarding_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('sits in the middle of a wide window and leads to the search', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const OnboardingScreen(),
        routes: {'/home': (_) => const Text('home')},
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final title = find.text('Welcome to Freelexity');
    expect(tester.getCenter(title).dx, closeTo(600, 1));

    for (final button in ['Next', 'Next', 'Start searching']) {
      await tester.tap(find.byTooltip(button).hitTestable().first);
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }
    expect(find.text('home'), findsOneWidget);
  });
}
