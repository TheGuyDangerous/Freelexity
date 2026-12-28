import 'package:material_ui/material_ui.dart';

import '../../../utils/search_times/search_times.dart';

class SearchTimesRow extends StatelessWidget {
  final String label;
  final List<String> values;

  const SearchTimesRow({super.key, required this.label, required this.values});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodySmall)),
          for (var i = 0; i < SearchTimes.shownQuestions; i++)
            SizedBox(
              width: 56,
              child: Text(
                values.elementAtOrNull(i) ?? '',
                textAlign: TextAlign.end,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: i == 0 ? FontWeight.bold : null,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
