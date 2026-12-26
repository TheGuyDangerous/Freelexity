import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../services/image_picker_service.dart';

class PhotoSearchButton extends StatelessWidget {
  final ValueChanged<ImagePickSource> onSelected;

  const PhotoSearchButton({super.key, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopupMenuButton<ImagePickSource>(
      key: const Key('photo-search'),
      tooltip: context.l10n.photoSearchGallery,
      icon: Icon(Iconsax.camera, color: theme.colorScheme.onSurface),
      onSelected: onSelected,
      itemBuilder: (context) => [
        PopupMenuItem(
          key: const Key('photo-search-camera'),
          value: ImagePickSource.camera,
          child: ListTile(
            leading: const Icon(Iconsax.camera),
            title: Text(context.l10n.photoSearchCamera),
          ),
        ),
        PopupMenuItem(
          key: const Key('photo-search-gallery'),
          value: ImagePickSource.gallery,
          child: ListTile(
            leading: const Icon(Iconsax.gallery),
            title: Text(context.l10n.photoSearchGallery),
          ),
        ),
      ],
    );
  }
}
