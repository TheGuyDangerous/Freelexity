import 'package:material_ui/material_ui.dart';
import 'package:iconsax/iconsax.dart';

class FullScreenImageBar extends StatelessWidget {
  final String websiteName;
  final String? favicon;

  const FullScreenImageBar({
    super.key,
    required this.websiteName,
    this.favicon,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Iconsax.close_square, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            Row(
              children: [
                if (favicon != null)
                  Image.network(
                    favicon!,
                    width: 16,
                    height: 16,
                    errorBuilder: (context, error, stackTrace) =>
                        const SizedBox(width: 16),
                  ),
                const SizedBox(width: 8),
                Text(websiteName, style: const TextStyle(color: Colors.white)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
