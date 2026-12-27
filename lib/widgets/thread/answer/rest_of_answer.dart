import 'package:material_ui/material_ui.dart';

import '../../../models/thread_section.dart';
import '../../../services/llm/prompt/cut_off_answer.dart';
import '../../common/skeleton/skeleton_line.dart';
import '../part_failed.dart';
import 'answer_text_style.dart';
import 'continue_answer_button.dart';

class RestOfAnswer extends StatelessWidget {
  final ThreadSection section;
  final VoidCallback? onContinue;

  const RestOfAnswer({
    super.key,
    required this.section,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final style = answerTextStyle(context).p;

    if (section.cutOffSummary != null) {
      return Column(
        children: [
          SkeletonLine(style: style),
          SkeletonLine(style: style, part: 0.6),
        ],
      );
    }
    if (!section.isAnswered || !isCutOff(section.summary!)) {
      return const SizedBox.shrink();
    }
    if (section.problem == null) {
      return ContinueAnswerButton(onPressed: onContinue);
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: PartFailed(problem: section.problem!, onRetry: onContinue),
    );
  }
}
