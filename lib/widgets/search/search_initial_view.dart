import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import '../../l10n/l10n.dart';
import '../../custom_page_route.dart';
import '../../models/search_suggestion.dart';
import 'grid_background.dart';
import 'sparkle_logo.dart';
import '../../screens/thread/thread_loading_screen.dart';

class _InfiniteScrollRow extends StatefulWidget {
  final List<SearchSuggestion> suggestions;
  final bool scrollLeft; // Direction of scroll

  const _InfiniteScrollRow({
    required this.suggestions,
    this.scrollLeft = true,
  });

  @override
  State<_InfiniteScrollRow> createState() => _InfiniteScrollRowState();
}

class _InfiniteScrollRowState extends State<_InfiniteScrollRow>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();

  /// Moves the row. Unlike a timer, it stops while another screen or tab
  /// covers this one, so the phone can rest.
  late final Ticker _ticker = createTicker(_scroll);
  Duration _lastTick = Duration.zero;

  /// In pixels per second.
  static const double _scrollSpeed = 62.5;

  /// The longest step, for the first frame after the row was covered.
  static const Duration _maxStep = Duration(milliseconds: 100);

  /// Whether the user asked the phone for less motion. The row then stands
  /// still and can be scrolled by hand.
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context) ||
        View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
    if (_reduceMotion) {
      _ticker.stop();
    } else if (!_ticker.isActive) {
      _lastTick = Duration.zero;
      _ticker.start();
    }
  }

  void _scroll(Duration elapsed) {
    final step = elapsed - _lastTick;
    _lastTick = elapsed;
    if (!_scrollController.hasClients) return;

    final distance = _scrollSpeed *
        (step < _maxStep ? step : _maxStep).inMicroseconds /
        Duration.microsecondsPerSecond;
    final maxOffset = _scrollController.position.maxScrollExtent;
    double nextOffset;
    if (widget.scrollLeft) {
      nextOffset = _scrollController.offset + distance;
      if (nextOffset >= maxOffset) {
        nextOffset = 0;
      }
    } else {
      nextOffset = _scrollController.offset - distance;
      if (nextOffset <= 0) {
        nextOffset = maxOffset;
      }
    }
    _scrollController.jumpTo(nextOffset);
  }

  void _handleTap(SearchSuggestion suggestion) {
    Navigator.of(context).push(
        fadePageRoute(context, ThreadLoadingScreen(query: suggestion.text)));
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      physics: _reduceMotion ? null : const NeverScrollableScrollPhysics(),
      itemCount: widget.suggestions.length * 2,
      itemBuilder: (context, index) {
        final suggestion =
            widget.suggestions[index % widget.suggestions.length];
        return Padding(
          padding: EdgeInsetsDirectional.only(
            start: index == 0 ? 16 : 8,
            end: 8,
          ),
          child: _SuggestionChip(
            suggestion: suggestion,
            onTap: () => _handleTap(suggestion),
          ),
        );
      },
    );
  }
}

class SearchInitialView extends StatelessWidget {
  const SearchInitialView({super.key});

  List<SearchSuggestion> _suggestions(AppLocalizations l10n) => [
        // First Row
        SearchSuggestion(text: l10n.suggestionLoveHormone, emoji: '💝'),
        SearchSuggestion(text: l10n.suggestionAntarctica, emoji: '🌏'),
        SearchSuggestion(text: l10n.suggestionTallestBuilding, emoji: '🏢'),
        SearchSuggestion(text: l10n.suggestionPlanes, emoji: '✈️'),
        SearchSuggestion(text: l10n.suggestionBlueSky, emoji: '🌤'),
        SearchSuggestion(text: l10n.suggestionDeepOcean, emoji: '🦑'),
        SearchSuggestion(text: l10n.suggestionSpaceHistory, emoji: '🚀'),
        SearchSuggestion(text: l10n.suggestionRainbows, emoji: '🌈'),

        // Second Row
        SearchSuggestion(text: l10n.suggestionPagers, emoji: '📟'),
        SearchSuggestion(text: l10n.suggestionIphoneRumors, emoji: '📱'),
        SearchSuggestion(text: l10n.suggestionAncientEgypt, emoji: '🔮'),
        SearchSuggestion(text: l10n.suggestionBees, emoji: '🐝'),
        SearchSuggestion(text: l10n.suggestionVolcanoes, emoji: '🌋'),
        SearchSuggestion(text: l10n.suggestionNorthernLights, emoji: '✨'),
        SearchSuggestion(text: l10n.suggestionVaccines, emoji: '💉'),
        SearchSuggestion(text: l10n.suggestionFastestAnimals, emoji: '🐆'),
      ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final suggestions = _suggestions(l10n);
    final firstRowSuggestions = suggestions.sublist(0, 8);
    final secondRowSuggestions = suggestions.sublist(8);
    final thirdRowSuggestions = [
      SearchSuggestion(text: l10n.suggestionOpenSource, emoji: '🔓'),
    ];

    return Stack(
      children: [
        CustomPaint(
          painter: GridBackgroundPainter(
            color: theme.colorScheme.onSurface,
            opacity: 0.03,
            gridSize: 100,
            strokeWidth: 1.0,
          ),
          size: Size.infinite,
        ),
        // Fills the space when there is enough of it, and scrolls when the
        // keyboard leaves too little.
        CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Column(
                    children: [
                      const Spacer(flex: 2),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SparkleLogo(
                              size: 64,
                              color: Color(0xFF7EB6FF),
                            ),
                            const SizedBox(height: 16),
                            // One line in every language: a longer
                            // translation shrinks instead of wrapping.
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 24),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  l10n.searchTagline,
                                  textAlign: TextAlign.center,
                                  style:
                                      theme.textTheme.headlineSmall?.copyWith(
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.8),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(flex: 2),
                      SizedBox(
                        height: 48,
                        child: _InfiniteScrollRow(
                          suggestions: firstRowSuggestions,
                          scrollLeft: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 48,
                        child: _InfiniteScrollRow(
                          suggestions: secondRowSuggestions,
                          scrollLeft: false,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 48,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          // Shrinks a suggestion that is too long for the
                          // screen in some languages instead of letting it
                          // overflow.
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: _SuggestionChip(
                              suggestion: thirdRowSuggestions[0],
                              onTap: () {
                                // TODO: Handle suggestion tap
                              },
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  final SearchSuggestion suggestion;
  final VoidCallback onTap;

  const _SuggestionChip({
    required this.suggestion,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.12),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                suggestion.emoji,
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(width: 8),
              Text(
                suggestion.text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
