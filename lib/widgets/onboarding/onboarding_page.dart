import 'package:iconsax/iconsax.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

import 'onboarding_button.dart';
import 'onboarding_text.dart';

class OnboardingPage extends StatelessWidget {
  final String title;
  final String text;
  final Color backgroundColor;
  final Widget? choices;
  final IconData buttonIcon;
  final String buttonLabel;
  final VoidCallback onPressed;

  const OnboardingPage({
    super.key,
    required this.title,
    required this.text,
    required this.backgroundColor,
    this.choices,
    this.buttonIcon = Iconsax.arrow_right_1,
    required this.buttonLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Container(
      width: size.width,
      height: size.height,
      color: backgroundColor,
      child: SafeArea(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              constraints: const BoxConstraints(maxWidth: 520),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 3,
                    child: Lottie.asset(
                      'assets/animations/freelexity-lightgrey.json',
                      fit: BoxFit.contain,
                    ),
                  ),
                  Expanded(
                    flex: choices == null ? 2 : 4,
                    child: OnboardingText(
                      title: title,
                      text: text,
                      choices: choices,
                    ),
                  ),
                ],
              ),
            ),
            PositionedDirectional(
              bottom: 30,
              end: 30,
              child: OnboardingButton(
                icon: buttonIcon,
                label: buttonLabel,
                iconColor: backgroundColor,
                onPressed: onPressed,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
