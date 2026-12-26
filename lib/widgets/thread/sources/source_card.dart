import 'package:material_ui/material_ui.dart';

import '../../../models/search_result.dart';
import 'site_favicon.dart';
import 'source_details_sheet.dart';

class SourceCard extends StatelessWidget {
  final int number;
  final Map<String, dynamic> source;
  final EdgeInsetsGeometry margin;

  const SourceCard({
    super.key,
    required this.number,
    required this.source,
    required this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final site = siteOf(source);

    return GestureDetector(
      onTap: () => showSourceDetails(context, source),
      child: Container(
        width: 200,
        margin: margin,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Text('$number', style: theme.textTheme.labelMedium),
            const SizedBox(width: 8),
            SiteFavicon(site: site),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    source['title'] as String? ?? '',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    site,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
