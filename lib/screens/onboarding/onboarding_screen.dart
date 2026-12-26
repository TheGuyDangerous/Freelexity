import 'package:liquid_swipe/liquid_swipe.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../utils/constants.dart';
import '../../widgets/onboarding/onboarding_choices.dart';
import '../../widgets/onboarding/onboarding_page.dart';
import '../../widgets/onboarding/onboarding_start_button.dart';

class OnboardingScreen extends StatelessWidget {
  static const Color _lastPageColor = Color.fromRGBO(15, 21, 19, 1);

  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      body: LiquidSwipe(
        pages: [
          OnboardingPage(
            title: l10n.onboardingWelcomeTitle(AppConstants.appName),
            text: l10n.onboardingWelcomeBody,
            backgroundColor: const Color.fromRGBO(17, 20, 25, 1),
          ),
          OnboardingPage(
            title: l10n.onboardingKeysTitle,
            text: l10n.onboardingKeysBody,
            backgroundColor: const Color.fromRGBO(26, 17, 18, 1),
            choices: const OnboardingChoices(),
          ),
          OnboardingPage(
            title: l10n.onboardingAiTitle,
            text: l10n.onboardingAiBody,
            backgroundColor: _lastPageColor,
            button: const OnboardingStartButton(iconColor: _lastPageColor),
          ),
        ],
        enableLoop: false,
        fullTransitionValue: 300,
        waveType: WaveType.liquidReveal,
        positionSlideIcon: 0.8,
      ),
    );
  }
}
