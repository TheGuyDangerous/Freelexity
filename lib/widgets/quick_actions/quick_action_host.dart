import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../services/image_search_service.dart';
import '../../services/quick_actions/quick_action_router.dart';
import '../../services/quick_actions/quick_action_source.dart';

/// Holds the quick action that is waiting for the search screen to run it.
class QuickActionDispatcher extends ChangeNotifier {
  QuickAction? _pending;

  QuickAction? get pending => _pending;

  /// Leaves [action] for the search screen, replacing an older one.
  void dispatch(QuickAction action) {
    _pending = action;
    notifyListeners();
  }

  /// The waiting action, which is no longer waiting afterwards.
  QuickAction? takePending() {
    final action = _pending;
    _pending = null;
    return action;
  }
}

/// What [QuickActionHost] shares with the [QuickActionListener]s below it.
class QuickActionScope extends InheritedWidget {
  const QuickActionScope({
    super.key,
    required this.dispatcher,
    required this.imageSearch,
    required super.child,
  });

  final QuickActionDispatcher dispatcher;
  final ImageSearchService imageSearch;

  @override
  bool updateShouldNotify(QuickActionScope oldWidget) =>
      dispatcher != oldWidget.dispatcher ||
      imageSearch != oldWidget.imageSearch;
}

/// Receives the quick actions of the home screen widgets.
///
/// Sits on the home screen. For every action it closes the screens pushed on
/// top of the home screen, calls [onAction] so the home screen can show the
/// search tab, and leaves the action for the [QuickActionListener] on the
/// search screen, which runs it as soon as it is built.
class QuickActionHost extends StatefulWidget {
  const QuickActionHost({
    super.key,
    required this.child,
    this.source = const HomeWidgetQuickActionSource(),
    this.imageSearch,
    this.onAction,
  });

  final Widget child;
  final QuickActionSource source;

  /// Turns photos into queries; the default uses image_picker and Groq.
  final ImageSearchService? imageSearch;

  final ValueChanged<QuickAction>? onAction;

  /// The nearest scope, or `null` outside a [QuickActionHost].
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
