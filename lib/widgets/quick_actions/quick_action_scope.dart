import 'package:material_ui/material_ui.dart';

import '../../services/photo/image_search_service.dart';
import 'quick_action_dispatcher.dart';

class QuickActionScope extends InheritedWidget {
  final QuickActionDispatcher dispatcher;
  final ImageSearchService imageSearch;

  const QuickActionScope({
    super.key,
    required this.dispatcher,
    required this.imageSearch,
    required super.child,
  });

  @override
  bool updateShouldNotify(QuickActionScope oldWidget) =>
      dispatcher != oldWidget.dispatcher ||
      imageSearch != oldWidget.imageSearch;
}
