import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../common/skeleton/soft_swap.dart';
import 'related_question_skeleton.dart';
import 'related_question_tile.dart';

class RelatedQuestions extends StatelessWidget {
  final List<String> questions;
  final int missing;
  final ValueChanged<String>? onQuestionSelected;

  const RelatedQuestions({
    super.key,
    required this.questions,
    this.missing = 0,
    required this.onQuestionSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final count = questions.length;
    final select = onQuestionSelected;
    if (count + missing == 0) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(
          color: theme.colorScheme.outlineVariant,
          thickness: 1,
          height: 32,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            context.l10n.threadRelated,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        for (var i = 0; i < count + missing; i++)
          SoftSwap(
            child: i < count
                ? RelatedQuestionTile(
                    question: questions[i],
                    onTap: select == null ? null : () => select(questions[i]),
                  )
                : const RelatedQuestionSkeleton(),
          ),
      ],
    );
  }
}
