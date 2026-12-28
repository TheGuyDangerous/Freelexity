import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/thread/thread_controller.dart';
import '../../../utils/search_times/search_step.dart';
import '../../../utils/search_times/search_times.dart';
import 'mark_shown_steps.dart';
import 'search_step_name.dart';
import 'search_times_row.dart';

class SearchTimesCard extends StatelessWidget {
  final ThreadController controller;
  final SearchTimes? times;

  const SearchTimesCard({super.key, required this.controller, this.times});

  void _markShown(SearchTimes times) {
    final section = controller.sections.lastOrNull;
    if (section != null) markShownSteps(section, times);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final times = this.times ?? searchTimes;

    return ListenableBuilder(
      listenable: Listenable.merge([controller, times]),
      builder: (context, child) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _markShown(times));
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              SearchTimesRow(label: l10n.searchTimesTitle, values: const []),
              for (final step in SearchStep.values)
                SearchTimesRow(
                  label: searchStepName(l10n, step),
                  values: [
                    for (final question in times.questions)
                      _seconds(question[step]),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  String _seconds(int? milliseconds) =>
      milliseconds == null ? '–' : (milliseconds / 1000).toStringAsFixed(2);
}
