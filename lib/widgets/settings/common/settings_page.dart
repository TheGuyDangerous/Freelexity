import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import '../../common/glass/glass_back_button.dart';
import '../../common/glass/glass_icon_button.dart';
import '../../common/glass/soft_top_edge.dart';
import 'settings_theme.dart';

class SettingsPage extends StatelessWidget {
  final String title;
  final Widget body;

  const SettingsPage({super.key, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return SettingsTheme(
      child: Scaffold(
        extendBodyBehindAppBar: LiquidGlass.isAvailable,
        appBar: AppBar(
          leadingWidth: GlassIconButton.barWidth,
          leading: GlassBackButton.inBar,
          title: Text(title),
        ),
        body: SoftTopEdge(child: body),
      ),
    );
  }
}
