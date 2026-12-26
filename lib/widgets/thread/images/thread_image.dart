import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import 'full_screen_image.dart';
import 'image_placeholder.dart';

class ThreadImage extends StatelessWidget {
  final Map<String, String?> image;

  const ThreadImage({super.key, required this.image});

  void _openFullScreen(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: false,
        pageBuilder: (context, _, _) => FullScreenImage(
          imageUrl: image['url'] ?? '',
          websiteName: image['websiteName'] ?? context.l10n.imageSourceUnknown,
          favicon: image['favicon'],
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  double? _progress(ImageChunkEvent loading) {
    final total = loading.expectedTotalBytes;
    return total == null ? null : loading.cumulativeBytesLoaded / total;
  }

  @override
  Widget build(BuildContext context) {
    final url = image['url'] ?? '';

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: GestureDetector(
        onTap: () => _openFullScreen(context),
        child: Hero(
          tag: url,
          child: Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              debugPrint('Error loading image: $error');
              return const ImagePlaceholder();
            },
            loadingBuilder: (context, child, loading) {
              if (loading == null) return child;
              return ImagePlaceholder(
                child: CircularProgressIndicator(value: _progress(loading)),
              );
            },
          ),
        ),
      ),
    );
  }
}
