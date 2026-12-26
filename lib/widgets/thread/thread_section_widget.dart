import 'package:material_ui/material_ui.dart';

import '../../models/thread_section.dart';
import 'images/image_section.dart';
import 'questions/question_failed.dart';
import 'questions/related_questions.dart';
import 'sources/sources_section.dart';
import 'summary_card.dart';

class ThreadSectionWidget extends StatelessWidget {
  final ThreadSection section;
  final ValueChanged<String> onFollowUpSelected;
  final VoidCallback onRetry;
  final ValueChanged<String> onSpeakPressed;
  final bool isSpeaking;

  const ThreadSectionWidget({
    super.key,
    required this.section,
    required this.onFollowUpSelected,
    required this.onRetry,
    required this.onSpeakPressed,
    required this.isSpeaking,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 8),
          child: Text(
            section.query,
            style: const TextStyle(
              fontFamily: 'Raleway',
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        if (section.failed)
          QuestionFailed(problem: section.problem, onRetry: onRetry),
        if (section.searchResults != null)
          SourcesSection(searchResults: section.searchResults!),
        if (section.images != null) ImageSection(images: section.images!),
        if (section.summary != null)
          SummaryCard(
            summary: section.summary!,
            onSpeakPressed: onSpeakPressed,
            isSpeaking: isSpeaking,
          ),
        if (section.relatedQuestions != null)
          RelatedQuestions(
            questions: section.relatedQuestions!,
            onQuestionSelected: onFollowUpSelected,
          ),
      ],
    );
  }
}
