import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'l10n/l10n.dart';
import './screens/splash_screen.dart';
import './screens/onboarding_screen.dart';
import './screens/home/home_screen.dart';
import 'theme/theme_provider.dart';
import './utils/constants.dart';
import './screens/assistant/assistant_app.dart';
import './widgets/keyboard_dismisser.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConstants.initialize();
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return MaterialApp(
          title: AppConstants.appName,
          theme: themeProvider.theme,
          localizationsDelegates: L10n.delegates,
          supportedLocales: L10n.supportedLocales,
          builder: (context, child) =>
              L10n.sync(context, KeyboardDismisser(child: child!)),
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
