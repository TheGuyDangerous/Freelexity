import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings_sync.dart';
import '../l10n/l10n.dart';
import '../l10n/locale_provider.dart';
import '../screens/home/home_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/splash/splash_screen.dart';
import '../theme/theme_provider.dart';
import '../utils/constants.dart';
import '../utils/liquid_glass.dart';
import '../widgets/common/keyboard_dismisser.dart';
import '../widgets/quick_actions/home_widget_syncer.dart';
import 'glass_page_transitions.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, LocaleProvider>(
      builder: (context, themeProvider, localeProvider, _) {
        return MaterialApp(
          title: AppConstants.appName,
          theme: LiquidGlass.isAvailable
              ? themeProvider.theme.copyWith(
                  pageTransitionsTheme: const GlassPageTransitions(),
                )
              : themeProvider.theme,
          locale: localeProvider.locale,
          localizationsDelegates: L10n.delegates,
          supportedLocales: L10n.supportedLocales,
          builder: (context, child) => AppStringsSync(
            child: HomeWidgetSyncer(child: KeyboardDismisser(child: child!)),
          ),
          home: const SplashScreen(),
          routes: {
            '/onboarding': (context) => const OnboardingScreen(),
            '/home': (context) => const HomeScreen(),
          },
        );
      },
    );
  }
}
