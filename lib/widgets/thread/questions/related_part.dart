import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../models/thread_part.dart';
import '../../../models/thread_section.dart';
import '../../../services/llm/related_questions_service.dart';
import '../../common/skeleton/soft_swap.dart';
import '../part_failed.dart';
import 'related_questions.dart';

class RelatedPart extends StatelessWidget {
  final ThreadSection section;
  final VoidCallback onRetry;
  final ValueChanged<String>? onQuestionSelected;

  const RelatedPart({
    super.key,
    required this.section,
    required this.onRetry,
    required this.onQuestionSelected,
  });

  @override
  Widget build(BuildContext context) {
    final questions = section.relatedQuestions ?? const [];
    final missing = section.loading.contains(ThreadPart.related)
        ? max(0, RelatedQuestionsService.maxQuestions - questions.length)
        : 0;

    return SoftSwap(
      child: section.failed.contains(ThreadPart.related) && questions.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: PartFailed(
                problem: context.l10n.threadRelatedFailed,
                onRetry: onRetry,
              ),
            )
          : questions.length + missing == 0
          ? const SizedBox(width: double.infinity)
          : RelatedQuestions(
              questions: questions,
              missing: missing,
              onQuestionSelected: onQuestionSelected,
            ),
    );
  }
}
