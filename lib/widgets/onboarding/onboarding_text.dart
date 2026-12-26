import 'package:material_ui/material_ui.dart';

class OnboardingText extends StatelessWidget {
  final String title;
  final String text;
  final Widget? choices;

  const OnboardingText({
    super.key,
    required this.title,
    required this.text,
    this.choices,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 90),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            text,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
          ?choices,
        ],
      ),
    );
  }
}
