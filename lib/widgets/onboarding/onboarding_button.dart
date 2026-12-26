import 'package:material_ui/material_ui.dart';

class OnboardingButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final VoidCallback onPressed;

  const OnboardingButton({
    super.key,
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      onPressed: onPressed,
      tooltip: label,
      style: IconButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: iconColor,
        padding: const EdgeInsets.all(16),
      ),
      icon: Icon(icon),
    );
  }
}
