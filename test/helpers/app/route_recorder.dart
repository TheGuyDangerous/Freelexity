import 'package:freelexity/app/custom_page_route.dart';
import 'package:material_ui/material_ui.dart';

class RouteRecorder extends NavigatorObserver {
  final pushed = <Route<dynamic>>[];

  List<Widget> get pages => [
    for (final route in pushed)
      if (route is CustomPageRoute)
        route.child
      else if (route is MaterialPageRoute)
        route.builder(navigator!.context),
  ];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute != null) pushed.add(route);
  }
}
