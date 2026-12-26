import 'package:material_ui/material_ui.dart';

import '../../../screens/thread/thread_search_controller.dart';
import 'draft_answer.dart';
import 'loading_shimmer.dart';
import 'search_progress.dart';

class ThreadLoadingBody extends StatelessWidget {
  final ThreadSearchController controller;

  const ThreadLoadingBody({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final draft = controller.draft;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SearchProgress(
            stage: controller.stage,
            provider: controller.provider,
            isSlow: controller.isSlow,
          ),
          if (draft == null)
            LoadingShimmer(
              isDarkMode: Theme.of(context).brightness == Brightness.dark,
            )
          else
            DraftAnswer(section: draft),
        ],
      ),
    );
  }
}
