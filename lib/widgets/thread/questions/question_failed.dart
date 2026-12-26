import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';

class QuestionFailed extends StatelessWidget {
  final String? problem;
  final VoidCallback onRetry;

  const QuestionFailed({super.key, this.problem, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(problem ?? context.l10n.threadQuestionFailed),
          const SizedBox(height: 8),
          FilledButton.tonal(
            onPressed: onRetry,
            child: Text(context.l10n.threadTryAgain),
          ),
        ],
      ),
    );
  }
}
