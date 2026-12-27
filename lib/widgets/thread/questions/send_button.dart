import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

class SendButton extends StatelessWidget {
  final bool isAnswering;
  final VoidCallback onPressed;

  const SendButton({
    super.key,
    required this.isAnswering,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (isAnswering) {
      return const SizedBox.square(
        dimension: 48,
        child: Padding(
          padding: EdgeInsets.all(14),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    return IconButton(
      icon: Icon(Iconsax.send_1, color: Theme.of(context).colorScheme.primary),
      onPressed: onPressed,
    );
  }
}
