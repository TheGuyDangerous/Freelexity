import 'package:material_ui/material_ui.dart';

import '../../models/disambiguation_option_model.dart';
import '../../screens/thread/thread_search_controller.dart';
import '../search/ambiguity_resolution_widget.dart';
import 'loading_shimmer.dart';
import 'search_progress.dart';

class ThreadLoadingBody extends StatelessWidget {
  final ThreadSearchController controller;
  final bool isSearch;
  final ValueChanged<DisambiguationOption> onMeaningSelected;
  final VoidCallback onContinueWithOriginal;

  const ThreadLoadingBody({
    super.key,
    required this.controller,
    required this.isSearch,
    required this.onMeaningSelected,
    required this.onContinueWithOriginal,
  });

  @override
  Widget build(BuildContext context) {
    if (controller.meanings.isNotEmpty) {
      return SingleChildScrollView(
        child: SafeArea(
          top: false,
          child: AmbiguityResolutionWidget(
            ambiguityResult: controller.ambiguity!,
            options: controller.meanings,
            onOptionSelected: onMeaningSelected,
            onContinueWithOriginal: onContinueWithOriginal,
          ),
        ),
      );
    }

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
