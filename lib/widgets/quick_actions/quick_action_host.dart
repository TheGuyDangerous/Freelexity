import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../services/photo/image_search_service.dart';
import '../../services/quick_actions/quick_action_router.dart';
import '../../services/quick_actions/quick_action_source.dart';
import 'quick_action_dispatcher.dart';
import 'quick_action_scope.dart';

class QuickActionHost extends StatefulWidget {
  final Widget child;
  final QuickActionSource source;
  final ImageSearchService? imageSearch;
  final ValueChanged<QuickAction>? onAction;

  const QuickActionHost({
    super.key,
    required this.child,
    this.source = const HomeWidgetQuickActionSource(),
    this.imageSearch,
    this.onAction,
  });

  static QuickActionScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<QuickActionScope>();

  @override
  State<QuickActionHost> createState() => _QuickActionHostState();
}

class _QuickActionHostState extends State<QuickActionHost> {
  final _dispatcher = QuickActionDispatcher();
  late final ImageSearchService _imageSearch =
      widget.imageSearch ?? ImageSearchService();
  StreamSubscription<QuickAction>? _launches;

  @override
  void initState() {
    super.initState();
    _launches = widget.source.launches().listen(
      _onLaunch,
      onError: (Object error) =>
          debugPrint('Could not read a home screen widget launch: $error'),
    );
  }

  void _onLaunch(QuickAction action) {
    if (!mounted) return;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) {
      Navigator.of(context).popUntil((other) => other == route);
    }
    widget.onAction?.call(action);
    _dispatcher.dispatch(action);
  }

  @override
  void dispose() {
    _launches?.cancel();
    _dispatcher.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => QuickActionScope(
    dispatcher: _dispatcher,
    imageSearch: _imageSearch,
    child: widget.child,
  );
}
