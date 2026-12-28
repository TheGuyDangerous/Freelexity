import 'package:material_ui/material_ui.dart';

import '../../utils/liquid_glass.dart';
import 'glass_search_layout.dart';
import 'search_initial_view.dart';

class SearchLayout extends StatelessWidget {
  final Widget input;

  const SearchLayout({super.key, required this.input});

  @override
  Widget build(BuildContext context) {
    if (LiquidGlass.isAvailable) return GlassSearchLayout(input: input);

    return SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, constraints) => Column(
          children: [
            const Expanded(child: SearchInitialView()),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: 16,
                  end: 16,
                  bottom: 16,
                ),
                child: input,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
