import 'package:cached_network_image/cached_network_image.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/picture/web_picture.dart';

class FullScreenPicture extends StatelessWidget {
  final String imageUrl;
  final String? thumbnail;

  const FullScreenPicture({
    super.key,
    required this.imageUrl,
    required this.thumbnail,
  });

  @override
  Widget build(BuildContext context) {
    const missing = Center(child: Icon(Iconsax.image, color: Colors.white54));
    final small = thumbnail == null
        ? null
        : WebPicture(
            address: thumbnail!,
            placeholder: missing,
            fit: BoxFit.contain,
          );

    return SizedBox.expand(
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.contain,
        placeholder: (context, url) =>
            small ?? const Center(child: CircularProgressIndicator()),
        errorWidget: (context, url, error) => small ?? missing,
      ),
    );
  }
}
