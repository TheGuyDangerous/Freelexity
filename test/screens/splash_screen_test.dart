import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/splash_screen.dart';
import 'package:freelexity/utils/constants.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app() {
  return MaterialApp(
    home: const SplashScreen(),
    routes: {
      '/onboarding': (_) => const Text('onboarding route'),
      '/home': (_) => const Text('home route'),
    },
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Lottie animations', () {
    // The app ships these files; lottie must still parse them after upgrades.
    for (final asset in [
      'assets/animations/splash-light.json',
      'assets/animations/freelexity-lightgrey.json',
    ]) {
      testWidgets('$asset loads as a composition', (tester) async {
        final composition = await tester.runAsync(
          () => AssetLottie(asset).load(),
        );

        expect(composition, isNotNull);
        expect(composition!.duration, greaterThan(Duration.zero));
        expect(composition.layers, isNotEmpty);
      });
    }
  });

  group('SplashScreen', () {
    testWidgets('shows the splash animation, then onboarding on first launch', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(_app());
      expect(find.byType(LottieBuilder), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();

      expect(find.text('onboarding route'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(AppConstants.kFirstLaunchKey), isFalse);
    });

    testWidgets('goes home when onboarding was already seen', (tester) async {
      SharedPreferences.setMockInitialValues({
        AppConstants.kFirstLaunchKey: false,
      });

      await tester.pumpWidget(_app());
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();

      expect(find.text('home route'), findsOneWidget);
    });
  });
}
