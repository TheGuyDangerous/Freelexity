import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/custom_page_route.dart';
import '../../../screens/thread/thread_loading_screen.dart';
import 'suggestion_chip.dart';
import 'suggestion_row.dart';

class SuggestionRowState extends State<SuggestionRow>
    with SingleTickerProviderStateMixin {
  static const double _pixelsPerSecond = 62.5;
  static const Duration _maxStep = Duration(milliseconds: 100);

  final ScrollController _scrollController = ScrollController();
  late final Ticker _ticker = createTicker(_scroll);
  Duration _lastTick = Duration.zero;
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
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

    final distance =
        _pixelsPerSecond *
        (step < _maxStep ? step : _maxStep).inMicroseconds /
        Duration.microsecondsPerSecond;
    final maxOffset = _scrollController.position.maxScrollExtent;
    double nextOffset;
    if (widget.scrollLeft) {
      nextOffset = _scrollController.offset + distance;
      if (nextOffset >= maxOffset) nextOffset = 0;
    } else {
      nextOffset = _scrollController.offset - distance;
      if (nextOffset <= 0) nextOffset = maxOffset;
    }
    _scrollController.jumpTo(nextOffset);
  }

  void _search(String query) {
    Navigator.of(context)
        .push(fadePageRoute(context, ThreadLoadingScreen(query: query)));
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = widget.suggestions;

    return ListView.builder(
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      physics: _reduceMotion ? null : const NeverScrollableScrollPhysics(),
      itemCount: suggestions.length * 2,
      itemBuilder: (context, index) {
        final suggestion = suggestions[index % suggestions.length];
        return Padding(
          padding: EdgeInsetsDirectional.only(
            start: index == 0 ? 16 : 8,
            end: 8,
          ),
          child: SuggestionChip(
            suggestion: suggestion,
            onTap: () => _search(suggestion.text),
          ),
        );
      },
    );
  }
}
