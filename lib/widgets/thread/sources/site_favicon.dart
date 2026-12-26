import 'package:material_ui/material_ui.dart';

import '../../../models/search_result.dart';

class SiteFavicon extends StatelessWidget {
  final String url;

  const SiteFavicon({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: ClipOval(
        child: Image.network(
          faviconFor(Uri.parse(url).host),
          width: 16,
          height: 16,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              Icon(Icons.public, size: 16, color: theme.colorScheme.onSurface),
        ),
      ),
    );
  }
}
