import 'package:material_ui/material_ui.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/constants.dart';

import 'dart:async';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _controller.forward();

    _timer = Timer(const Duration(milliseconds: 1500), () async {
      final prefs = await SharedPreferences.getInstance();
      final isFirstLaunch = prefs.getBool(AppConstants.kFirstLaunchKey) ?? true;

      if (isFirstLaunch) {
        await prefs.setBool(AppConstants.kFirstLaunchKey, false);
        if (mounted) {
          unawaited(Navigator.of(context).pushReplacementNamed('/onboarding'));
        }
      } else {
        if (mounted) {
          unawaited(Navigator.of(context).pushReplacementNamed('/home'));
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: Center(
        child: Lottie.asset(
          'assets/animations/splash-light.json',
          controller: _controller,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
