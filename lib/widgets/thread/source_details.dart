import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/l10n.dart';
import '../../services/web_scraper_service.dart';
import 'site_favicon.dart';

class SourceDetails extends StatelessWidget {
  final Map<String, dynamic> source;

  const SourceDetails({super.key, required this.source});

  String get _url => source['url'] as String? ?? '';

  String _text(String key) {
    return (source[key] as String? ?? '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'[\p{Cc}\u200B\uFEFF\uFFFD]', unicode: true), '')
        .trim();
  }

  Future<void> _visitWebsite() async {
    final url = Uri.parse(_url);
    if (await canLaunchUrl(url)) await launchUrl(url);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final title = _text('title');
    final content = _text('scrapedContent');
    final isUnreadable =
        content.isEmpty || WebScraperService.isFailure(content);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SiteFavicon(url: _url),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title.isEmpty ? l10n.sourceNoTitle : title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            Uri.parse(_url).host,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isUnreadable ? l10n.sourceContentUnavailable : content,
            style: theme.textTheme.bodyMedium,
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),
          FilledButton.tonal(
            onPressed: _visitWebsite,
            child: Text(l10n.sourceVisitWebsite),
          ),
        ],
      ),
    );
  }
}
