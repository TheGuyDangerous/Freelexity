import 'package:material_ui/material_ui.dart';

Route<void> fadePageRoute(BuildContext context, Widget page) =>
    Theme.of(context).platform == TargetPlatform.iOS
    ? MaterialPageRoute<void>(builder: (_) => page)
    : CustomPageRoute(child: page);

class CustomPageRoute extends PageRouteBuilder<void> {
  final Widget child;

  CustomPageRoute({required this.child})
    : super(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, _, _) => child,
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      );
}
