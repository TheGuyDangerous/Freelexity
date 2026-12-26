import 'package:material_ui/material_ui.dart';

import '../../models/thread_part.dart';
import '../../models/thread_section.dart';
import '../../screens/thread/thread_controller.dart';
import 'answer/summary_card.dart';
import 'images/images_part.dart';
import 'questions/question_title.dart';
import 'questions/related_part.dart';
import 'sources/sources_part.dart';

class ThreadSectionWidget extends StatelessWidget {
  final ThreadSection section;
  final ThreadController controller;
  final ValueChanged<String> onSpeakPressed;
  final bool isSpeaking;

  const ThreadSectionWidget({
    super.key,
    required this.section,
    required this.controller,
    required this.onSpeakPressed,
    required this.isSpeaking,
  });

  @override
  Widget build(BuildContext context) {
    final retry = controller.isLoading
        ? null
        : () => controller.search(context, section);
    final hasAnswer =
        section.summary != null ||
        section.loading.contains(ThreadPart.answer) ||
        section.failed.contains(ThreadPart.answer);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QuestionTitle(section.query),
        SourcesPart(section: section, onRetry: retry),
        ImagesPart(
          section: section,
          onRetry: () => controller.extras.loadImages(section),
        ),
        if (hasAnswer)
          SummaryCard(
            section: section,
            onRetry: retry,
            onContinue: controller.isLoading
                ? null
                : () => controller.continueWriting(section),
            onSpeakPressed: onSpeakPressed,
            isSpeaking: isSpeaking,
          ),
        RelatedPart(
          section: section,
          onRetry: () => controller.extras.loadRelated(section),
          onQuestionSelected: controller.isLoading
              ? null
              : (question) => controller.ask(context, question),
        ),
      ],
    );
  }
}
