import 'package:material_ui/material_ui.dart';

import '../../../models/search_suggestion.dart';
import 'suggestion_row_state.dart';

class SuggestionRow extends StatefulWidget {
  final List<SearchSuggestion> suggestions;
  final bool scrollLeft;

  const SuggestionRow({
    super.key,
    required this.suggestions,
    this.scrollLeft = true,
  });

  @override
  State<SuggestionRow> createState() => SuggestionRowState();
}
