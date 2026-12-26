import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

class OnboardingStartButton extends StatelessWidget {
  final Color iconColor;

  const OnboardingStartButton({super.key, required this.iconColor});

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
      style: FilledButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: iconColor,
        shape: const CircleBorder(),
        padding: const EdgeInsets.all(16),
      ),
      child: Icon(Iconsax.search_normal, color: iconColor),
    );
  }
}
