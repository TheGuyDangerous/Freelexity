import 'package:material_ui/material_ui.dart';

import 'site_favicon.dart';

class SourceTitle extends StatelessWidget {
  final String site;
  final String title;

  const SourceTitle({super.key, required this.site, required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        SiteFavicon(site: site),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
