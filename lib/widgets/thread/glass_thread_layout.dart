import 'package:material_ui/material_ui.dart';

import '../common/glass/soft_bottom_edge.dart';
import '../common/glass/soft_top_edge.dart';
import '../settings/common/settings_theme.dart';
import 'thread_app_bar.dart';

class GlassThreadLayout extends StatelessWidget {
  final ThreadAppBar appBar;
  final Widget sections;
  final Widget input;

  const GlassThreadLayout({
    super.key,
    required this.appBar,
    required this.sections,
    required this.input,
  });

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return SettingsTheme(
      child: Scaffold(
        extendBody: true,
        extendBodyBehindAppBar: true,
        appBar: appBar,
        body: SoftTopEdge(
          child: SoftBottomEdge(
            child: SafeArea(top: false, bottom: false, child: sections),
          ),
        ),
        bottomNavigationBar: Padding(
          padding: EdgeInsets.only(bottom: keyboard),
          child: SafeArea(
            top: false,
            minimum: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: input,
          ),
        ),
      ),
    );
  }
}
