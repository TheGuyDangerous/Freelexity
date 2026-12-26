import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'l10n/app_strings_sync.dart';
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

@pragma('vm:entry-point')
void assistantMain() => runAssistant();
