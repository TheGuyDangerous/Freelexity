import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

class HistoryThumbnail extends StatelessWidget {
  final String url;

  const HistoryThumbnail({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: CachedNetworkImage(
        imageUrl: url,
        width: 160,
        height: 120,
        fit: BoxFit.cover,
        placeholder: (_, _) => Container(
          width: 160,
          height: 120,
          color: theme.colorScheme.surfaceContainerHighest,
        ),
        errorWidget: (_, _, _) => const SizedBox.shrink(),
      ),
    );
  }
}
