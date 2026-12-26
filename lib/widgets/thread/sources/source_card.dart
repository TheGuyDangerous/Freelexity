import 'package:material_ui/material_ui.dart';

import '../../../models/search_result.dart';
import 'site_favicon.dart';
import 'source_card_frame.dart';
import 'source_details_sheet.dart';
import 'source_picture.dart';

class SourceCard extends StatelessWidget {
  final int number;
  final Map<String, dynamic> source;

  const SourceCard({super.key, required this.number, required this.source});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final picture = source['picture'] as String?;
    final isVideo = source['isVideo'] == true;

    return GestureDetector(
      onTap: () => showSourceDetails(context, source),
      child: SourceCardFrame(
        number: number,
        icon: SiteFavicon.ofSource(source),
        title: Text(
          source['title'] as String? ?? '',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        site: Text(
          siteOf(source),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        picture: picture != null || isVideo
            ? SourcePicture(address: picture, isVideo: isVideo)
            : null,
      ),
    );
  }
}
