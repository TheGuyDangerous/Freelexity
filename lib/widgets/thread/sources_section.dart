import 'package:material_ui/material_ui.dart';
import 'package:iconsax/iconsax.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/l10n.dart';
import '../../services/web_scraper_service.dart';

class SourcesSection extends StatefulWidget {
  final List<Map<String, dynamic>> searchResults;

  const SourcesSection({super.key, required this.searchResults});

  @override
  State<SourcesSection> createState() => SourcesSectionState();
}

class SourcesSectionState extends State<SourcesSection> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () {
        setState(() {
          _isExpanded = !_isExpanded;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: _isExpanded ? null : 80,
        margin: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Container(
              height: 80,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Iconsax.document, color: theme.colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        context.l10n.threadSources,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      _buildFaviconStack(theme),
                      const SizedBox(width: 8),
                      Icon(
                        _isExpanded
                            ? Icons.arrow_drop_up
                            : Icons.arrow_drop_down,
                        color: theme.colorScheme.onSurface,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (_isExpanded)
              SizedBox(
                height: 80,
                child: ScrollConfiguration(
                  behavior: BouncyScrollBehavior(),
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: widget.searchResults.length,
                    itemBuilder: (context, index) {
                      final result = widget.searchResults[index];
                      final isLastItem =
                          index == widget.searchResults.length - 1;
                      return GestureDetector(
                        onTap: () => _showSourceDetails(context, result),
                        child: Container(
                          width: 200,
                          margin: EdgeInsetsDirectional.only(
                            start: index == 0 ? 16 : 8,
                            end: isLastItem ? 10 : 2,
                            bottom: 16,
                          ),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              _buildFavicon(result['url'] as String?, theme),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      result['title'] as String? ?? '',
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      Uri.parse(result['url'] as String? ?? '')
                                          .host,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme.colorScheme.onSurface
                                                .withValues(alpha: 0.7),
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
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFavicon(String? url, ThemeData theme) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant, width: 1),
      ),
      child: ClipOval(
        child: Image.network(
          'https://www.google.com/s2/favicons?domain=${Uri.parse(url ?? '').host}&sz=64',
          width: 16,
          height: 16,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Icon(
              Icons.public,
              size: 16,
              color: theme.colorScheme.onSurface,
            );
          },
        ),
      ),
    );
  }

  Widget _buildFaviconStack(ThemeData theme) {
    final List<Widget> favicons = [];
    for (int i = 0; i < widget.searchResults.length && i < 2; i++) {
      favicons.add(
        PositionedDirectional(
          start: i * 15.0,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.colorScheme.surface,
              border: Border.all(
                color: theme.colorScheme.outlineVariant,
                width: 1,
              ),
            ),
            child: ClipOval(
              child: Image.network(
                'https://www.google.com/s2/favicons?domain=${Uri.parse(widget.searchResults[i]['url'] as String? ?? '').host}&sz=64',
                width: 16,
                height: 16,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.public,
                    size: 16,
                    color: theme.colorScheme.onSurface,
                  );
                },
              ),
            ),
          ),
        ),
      );
    }
    return SizedBox(width: 40, height: 24, child: Stack(children: favicons));
  }

  void _showSourceDetails(BuildContext context, Map<String, dynamic> result) {
    final theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      // As high as it needs to be, and scrolling when that is too much.
      isScrollControlled: true,
      useSafeArea: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.8,
      ),
      builder: (context) => DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainer,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24.0),
            topRight: Radius.circular(24.0),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(child: _buildPanel(context, result)),
        ),
      ),
    );
  }

  Widget _buildPanel(BuildContext context, Map<String, dynamic> result) {
    final theme = Theme.of(context);
    final title = _cleanText(result['title'] as String? ?? '');
    final String cleanTitle = title.isEmpty
        ? context.l10n.sourceNoTitle
        : title;
    final content = _cleanText(result['scrapedContent'] as String? ?? '');
    // Empty when the page could not be read and the search provider had no
    // description either. Older saved threads have the scraper's own note,
    // which is in English.
    final String cleanContent =
        content.isEmpty || WebScraperService.isFailure(content)
        ? context.l10n.sourceContentUnavailable
        : content;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildFavicon(result['url'] as String?, theme),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      cleanTitle,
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
                Uri.parse(result['url'] as String? ?? '').host,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                cleanContent,
                style: theme.textTheme.bodyMedium,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: () async {
                  final url = Uri.parse(result['url'] as String? ?? '');
                  if (await canLaunchUrl(url)) {
                    await launchUrl(url);
                  }
                },
                child: Text(context.l10n.sourceVisitWebsite),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Collapses whitespace and drops control and invisible characters.
  /// Letters outside ASCII stay: page titles and text can be in any
  /// language (Hindi pages would otherwise show nothing at all).
  String _cleanText(String text) {
    return text
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'[\p{Cc}\u200B\uFEFF\uFFFD]', unicode: true), '')
        .trim();
  }
}

class BouncyScrollBehavior extends ScrollBehavior {
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics();
  }
}
