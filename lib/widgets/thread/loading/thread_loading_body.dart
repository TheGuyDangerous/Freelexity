import 'package:material_ui/material_ui.dart';

import '../../../screens/thread/thread_search_controller.dart';
import 'loading_shimmer.dart';
import 'search_progress.dart';

class ThreadLoadingBody extends StatelessWidget {
  final ThreadSearchController controller;
  final bool isSearch;

  const ThreadLoadingBody({
    super.key,
    required this.controller,
    required this.isSearch,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isSearch)
            SearchProgress(
              stage: controller.stage,
              provider: controller.provider,
              isSlow: controller.isSlow,
            ),
          LoadingShimmer(
            isDarkMode: Theme.of(context).brightness == Brightness.dark,
          ),
        ],
      ),
    );
  }
}
