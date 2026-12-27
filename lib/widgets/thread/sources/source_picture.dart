import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/picture/web_picture.dart';

class SourcePicture extends StatelessWidget {
  final String? address;
  final bool isVideo;
  final double width;
  final double height;

  const SourcePicture({
    super.key,
    required this.address,
    required this.isVideo,
    this.width = 64,
    this.height = 48,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final empty = ColoredBox(
      color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
      child: SizedBox(width: width, height: height),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (address == null)
            empty
          else
            WebPicture(
              address: address!,
              placeholder: empty,
              width: width,
              height: height,
            ),
          if (isVideo)
            Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: const Icon(Iconsax.play5, size: 14, color: Colors.white),
            ),
        ],
      ),
    );
  }
}
