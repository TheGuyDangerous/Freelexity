import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/l10n.dart';
import '../../../models/search_result.dart';
import '../../../services/search/web_scraper_service.dart';
import '../../common/glass/glass_button.dart';
import '../../common/glass/glass_style.dart';
import 'source_details_picture.dart';
import 'source_title.dart';

class SourceDetails extends StatelessWidget {
  final Map<String, dynamic> source;

  const SourceDetails({super.key, required this.source});

  String _text(String key) {
    return (source[key] as String? ?? '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'[\p{Cc}\u200B\uFEFF\uFFFD]', unicode: true), '')
        .trim();
  }

  Future<void> _visitWebsite() async {
    final url = Uri.parse(source['url'] as String? ?? '');
    if (await canLaunchUrl(url)) await launchUrl(url);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final title = _text('title');
    final page = _text('scrapedContent');
    final content = page.isEmpty || WebScraperService.isFailure(page)
        ? _text('description')
        : page;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SourceTitle(
            source: source,
            title: title.isEmpty ? l10n.sourceNoTitle : title,
          ),
          const SizedBox(height: 8),
          Text(
            siteOf(source),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 16),
          if (source['picture'] != null) SourceDetailsPicture(source: source),
          Text(
            content.isEmpty ? l10n.sourceContentUnavailable : content,
            style: theme.textTheme.bodyMedium,
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),
          GlassButton(
            text: l10n.sourceVisitWebsite,
            style: GlassStyle.tinted,
            onPressed: _visitWebsite,
            fallback: FilledButton.tonal(
              onPressed: _visitWebsite,
              child: Text(l10n.sourceVisitWebsite),
            ),
          ),
        ],
      ),
    );
  }
}
