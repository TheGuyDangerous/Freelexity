import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../models/search_suggestion.dart';
import 'suggestion_chip.dart';
import 'suggestion_row.dart';
import 'suggestion_texts.dart';

class SearchSuggestions extends StatelessWidget {
  const SearchSuggestions({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      children: [
        SizedBox(
          height: 48,
          child: SuggestionRow(suggestions: firstRowSuggestions(l10n)),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 48,
          child: SuggestionRow(
            suggestions: secondRowSuggestions(l10n),
            scrollLeft: false,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SuggestionChip(
              suggestion: SearchSuggestion(
                text: l10n.suggestionOpenSource,
                emoji: '🔓',
              ),
              onTap: () {},
            ),
          ),
        ),
      ],
    );
  }
}
