import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'l10n/l10n.dart';
import 'l10n/locale_provider.dart';
import './screens/splash_screen.dart';
import './screens/onboarding_screen.dart';
import './screens/home/home_screen.dart';
import 'theme/theme_provider.dart';
import './utils/constants.dart';
import './screens/assistant/assistant_app.dart';
import './widgets/keyboard_dismisser.dart';
import './widgets/quick_actions/home_widget_syncer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConstants.initialize();
  // Read before the first frame so the app does not start in another language.
  final localeProvider = await LocaleProvider.load(syncWithAndroid: true);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
        ChangeNotifierProvider.value(value: localeProvider),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, LocaleProvider>(
      builder: (context, themeProvider, localeProvider, _) {
        return MaterialApp(
          title: AppConstants.appName,
          theme: themeProvider.theme,
          locale: localeProvider.locale,
          localizationsDelegates: L10n.delegates,
          supportedLocales: L10n.supportedLocales,
          // The home screen widgets follow the app's theme and language.
          builder: (context, child) => L10n.sync(
            context,
            HomeWidgetSyncer(child: KeyboardDismisser(child: child!)),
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

/// Entry point of the Android assistant overlay (AssistantActivity runs it
/// in its own engine instead of [main]).
@pragma('vm:entry-point')
void assistantMain() => runAssistant();
