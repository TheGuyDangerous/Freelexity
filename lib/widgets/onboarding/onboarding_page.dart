import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

import 'onboarding_text.dart';

class OnboardingPage extends StatelessWidget {
  final String title;
  final String text;
  final Color backgroundColor;
  final Widget? choices;
  final Widget? button;

  const OnboardingPage({
    super.key,
    required this.title,
    required this.text,
    required this.backgroundColor,
    this.choices,
    this.button,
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
          children: [
            Padding(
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
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          OnboardingText(title: title, text: text),
                          ?choices,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (button != null)
              PositionedDirectional(bottom: 30, end: 30, child: button!),
          ],
        ),
      ),
    );
  }
}
