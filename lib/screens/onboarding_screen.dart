import 'package:material_ui/material_ui.dart';
import 'package:liquid_swipe/liquid_swipe.dart';
import 'package:lottie/lottie.dart';
import 'package:iconsax/iconsax.dart';
import '../l10n/l10n.dart';
import '../utils/constants.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pages = [
      _buildPage(
        context,
        title: l10n.onboardingWelcomeTitle(AppConstants.appName),
        subtitle: l10n.onboardingWelcomeBody,
        animationPath: 'assets/animations/freelexity-lightgrey.json',
        backgroundColor: const Color.fromRGBO(17, 20, 25, 1),
        contentColor: Colors.white,
      ),
      _buildPage(
        context,
        title: l10n.onboardingKeysTitle,
        subtitle: l10n.onboardingKeysBody,
        animationPath: 'assets/animations/freelexity-lightgrey.json',
        backgroundColor: const Color.fromRGBO(26, 17, 18, 1),
        contentColor: Colors.white,
      ),
      _buildPage(
        context,
        title: l10n.onboardingAiTitle,
        subtitle: l10n.onboardingAiBody,
        animationPath: 'assets/animations/freelexity-lightgrey.json',
        backgroundColor: const Color.fromRGBO(15, 21, 19, 1),
        contentColor: Colors.white,
        showButton: true,
      ),
    ];

    return Scaffold(
      body: LiquidSwipe(
        pages: pages,
        enableLoop: false,
        fullTransitionValue: 300,
        waveType: WaveType.liquidReveal,
        positionSlideIcon: 0.8,
      ),
    );
  }

  Widget _buildPage(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String animationPath,
    required Color backgroundColor,
    required Color contentColor,
    bool showButton = false,
  }) {
    final theme = Theme.of(context);

    return Container(
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height,
      color: backgroundColor,
      child: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 3,
                    child: Lottie.asset(
                      animationPath,
                      fit: BoxFit.contain,
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: contentColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          subtitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: contentColor.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (showButton)
              PositionedDirectional(
                bottom: 30,
                end: 30,
                child: FilledButton(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/home');
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: contentColor,
                    foregroundColor: backgroundColor,
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(16),
                  ),
                  child: Icon(
                    Iconsax.search_normal,
                    color: backgroundColor,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
