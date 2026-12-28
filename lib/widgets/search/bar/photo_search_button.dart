import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../services/photo/picked_image.dart';
import '../../common/glass/glass_menu_button.dart';
import '../../common/glass/glass_menu_item.dart';
import '../../common/glass/glass_style.dart';

class PhotoSearchButton extends StatelessWidget {
  final ValueChanged<ImagePickSource> onSelected;

  const PhotoSearchButton({super.key, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return GlassMenuButton<ImagePickSource>(
      icon: Iconsax.camera,
      label: l10n.photoSearchGallery,
      style: GlassStyle.plain,
      color: theme.colorScheme.onSurface,
      items: [
        GlassMenuItem(
          value: ImagePickSource.camera,
          title: l10n.photoSearchCamera,
          icon: Iconsax.camera,
        ),
        GlassMenuItem(
          value: ImagePickSource.gallery,
          title: l10n.photoSearchGallery,
          icon: Iconsax.gallery,
        ),
      ],
      onSelected: onSelected,
      fallback: PopupMenuButton<ImagePickSource>(
        key: const Key('photo-search'),
        tooltip: l10n.photoSearchGallery,
        icon: Icon(Iconsax.camera, color: theme.colorScheme.onSurface),
        onSelected: onSelected,
        itemBuilder: (context) => [
          PopupMenuItem(
            key: const Key('photo-search-camera'),
            value: ImagePickSource.camera,
            child: ListTile(
              leading: const Icon(Iconsax.camera),
              title: Text(l10n.photoSearchCamera),
            ),
          ),
          PopupMenuItem(
            key: const Key('photo-search-gallery'),
            value: ImagePickSource.gallery,
            child: ListTile(
              leading: const Icon(Iconsax.gallery),
              title: Text(l10n.photoSearchGallery),
            ),
          ),
        ],
      ),
    );
  }
}
