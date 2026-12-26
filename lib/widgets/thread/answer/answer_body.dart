import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../models/thread_part.dart';
import '../../../models/thread_section.dart';
import '../../../services/llm/prompt/cut_off_answer.dart';
import '../../common/skeleton/soft_swap.dart';
import '../part_failed.dart';
import 'answer_skeleton.dart';
import 'answer_text.dart';
import 'continue_answer_button.dart';
import 'slow_answer_hint.dart';

class AnswerBody extends StatelessWidget {
  final ThreadSection section;
  final VoidCallback? onRetry;
  final VoidCallback? onContinue;

  const AnswerBody({
    super.key,
    required this.section,
    required this.onRetry,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final summary = section.summary;
    final isLoading = section.loading.contains(ThreadPart.answer);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: isLoading ? AnswerSkeleton.heightIn(context) : 0,
          ),
          child: SoftSwap(
            child: section.failed.contains(ThreadPart.answer)
                ? PartFailed(
                    problem:
                        section.problem ?? context.l10n.threadQuestionFailed,
                    onRetry: onRetry,
                  )
                : summary == null
                ? const AnswerSkeleton()
                : AnswerText(
                    text: summary,
                    isBeingWritten: isLoading,
                    sources: section.searchResults ?? const [],
                  ),
          ),
        ),
        if (isLoading && summary == null && section.isSlow)
          const SlowAnswerHint(),
        if (section.isAnswered && isCutOff(summary!))
          ContinueAnswerButton(onPressed: onContinue),
      ],
    );
  }
}
