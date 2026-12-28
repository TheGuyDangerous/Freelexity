import 'package:material_ui/material_ui.dart';

import '../../utils/liquid_glass.dart';
import 'glass_thread_layout.dart';
import 'thread_app_bar.dart';

class ThreadLayout extends StatelessWidget {
  final ThreadAppBar appBar;
  final Widget sections;
  final Widget input;

  const ThreadLayout({
    super.key,
    required this.appBar,
    required this.sections,
    required this.input,
  });

  @override
  Widget build(BuildContext context) {
    if (LiquidGlass.isAvailable) {
      return GlassThreadLayout(
        appBar: appBar,
        sections: sections,
        input: input,
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            appBar,
            Expanded(child: sections),
            Padding(padding: const EdgeInsets.all(16), child: input),
          ],
        ),
      ),
    );
  }
}
