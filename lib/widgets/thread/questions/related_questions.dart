import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import 'related_question_tile.dart';

class RelatedQuestions extends StatelessWidget {
  final List<String> questions;
  final ValueChanged<String> onQuestionSelected;

  const RelatedQuestions({
    super.key,
    required this.questions,
    required this.onQuestionSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (questions.isEmpty) {
      return const SizedBox.shrink();
    }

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
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: questions.length,
          itemBuilder: (context, index) => RelatedQuestionTile(
            question: questions[index],
            onTap: () => onQuestionSelected(questions[index]),
          ),
        ),
      ],
    );
  }
}
