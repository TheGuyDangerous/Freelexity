import 'package:material_ui/material_ui.dart';

import '../common/glass/soft_top_edge.dart';
import 'search_initial_view.dart';

class GlassSearchLayout extends StatelessWidget {
  final Widget input;

  const GlassSearchLayout({super.key, required this.input});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: SoftTopEdge(
        color: Theme.of(context).colorScheme.surface,
        child: const SearchInitialView(),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.symmetric(horizontal: 16),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: input,
        ),
      ),
    );
  }
}
