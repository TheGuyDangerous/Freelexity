import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../utils/liquid_glass.dart';
import '../../common/glass/glass_backstop.dart';
import '../../common/picture/web_picture.dart';
import 'full_screen_image.dart';
import 'image_placeholder.dart';

class ThreadImage extends StatelessWidget {
  final Map<String, String?> image;

  const ThreadImage({super.key, required this.image});

  void _openFullScreen(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: false,
        pageBuilder: (context, _, _) => GlassBackstop(
          child: FullScreenImage(
            imageUrl: image['url'] ?? '',
            thumbnail: image['thumbnail'],
            websiteName:
                image['websiteName'] ?? context.l10n.imageSourceUnknown,
            favicon: image['favicon'],
          ),
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = image['url'] ?? '';

    return ClipRRect(
      borderRadius: BorderRadius.circular(LiquidGlass.isAvailable ? 18 : 12),
      child: GestureDetector(
        onTap: () => _openFullScreen(context),
        child: Hero(
          tag: url,
          child: WebPicture(
            address: image['thumbnail'] ?? url,
            placeholder: const ImagePlaceholder(),
          ),
        ),
      ),
    );
  }
}
