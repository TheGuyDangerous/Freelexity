import 'package:iconsax/iconsax.dart';
import 'package:liquid_swipe/liquid_swipe.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../utils/constants.dart';
import '../../widgets/onboarding/onboarding_choices.dart';
import '../../widgets/onboarding/onboarding_page.dart';
import 'onboarding_screen.dart';

class OnboardingScreenState extends State<OnboardingScreen> {
  final LiquidController _controller = LiquidController();

  void _show(int page) => _controller.animateToPage(page: page);

  void _start() => Navigator.pushReplacementNamed(context, '/home');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      body: LiquidSwipe(
        liquidController: _controller,
        pages: [
          OnboardingPage(
            title: l10n.onboardingWelcomeTitle(AppConstants.appName),
            text: l10n.onboardingWelcomeBody,
            backgroundColor: const Color.fromRGBO(17, 20, 25, 1),
            buttonLabel: l10n.onboardingNext,
            onPressed: () => _show(1),
          ),
          OnboardingPage(
            title: l10n.onboardingKeysTitle,
            text: l10n.onboardingKeysBody,
            backgroundColor: const Color.fromRGBO(26, 17, 18, 1),
            choices: const OnboardingChoices(),
            buttonLabel: l10n.onboardingNext,
            onPressed: () => _show(2),
          ),
          OnboardingPage(
            title: l10n.onboardingAiTitle,
            text: l10n.onboardingAiBody,
            backgroundColor: const Color.fromRGBO(15, 21, 19, 1),
            buttonIcon: Iconsax.search_normal,
            buttonLabel: l10n.onboardingStart,
            onPressed: _start,
          ),
        ],
        enableLoop: false,
        fullTransitionValue: 300,
        waveType: WaveType.liquidReveal,
      ),
    );
  }
}
