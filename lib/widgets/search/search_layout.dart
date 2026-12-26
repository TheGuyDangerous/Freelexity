import 'package:material_ui/material_ui.dart';

import 'search_initial_view.dart';

class SearchLayout extends StatelessWidget {
  final Widget input;

  const SearchLayout({super.key, required this.input});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: false,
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
