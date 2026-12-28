import 'package:material_ui/material_ui.dart';

import 'grid_background.dart';
import 'start/search_suggestions.dart';
import 'start/search_welcome.dart';

class SearchInitialView extends StatelessWidget {
  const SearchInitialView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Stack(
      children: [
        CustomPaint(
          painter: GridBackgroundPainter(
            color: theme.colorScheme.onSurface,
            opacity: 0.03,
            gridSize: 100,
            strokeWidth: 1.0,
          ),
          size: Size.infinite,
        ),
        CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: const Column(
                      children: [
                        Spacer(flex: 2),
                        SearchWelcome(),
                        Spacer(flex: 2),
                        SearchSuggestions(),
                        Spacer(),
                        SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
