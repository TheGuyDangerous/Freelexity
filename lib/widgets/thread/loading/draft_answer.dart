import 'package:material_ui/material_ui.dart';

import '../../../models/thread_section.dart';
import '../questions/question_title.dart';
import '../sources/sources_section.dart';
import '../summary_card.dart';

class DraftAnswer extends StatelessWidget {
  final ThreadSection section;

  const DraftAnswer({super.key, required this.section});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QuestionTitle(section.query),
        SourcesSection(searchResults: section.searchResults ?? const []),
        SummaryCard(
          summary: section.summary ?? '',
          model: section.model,
          onSpeakPressed: null,
          isSpeaking: false,
        ),
      ],
    );
  }
}
