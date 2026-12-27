import 'package:material_ui/material_ui.dart';

import '../../common/skeleton/skeleton_line.dart';

class RelatedQuestionSkeleton extends StatelessWidget {
  const RelatedQuestionSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;

    return ListTile(
      title: Column(
        children: [
          SkeletonLine(style: style, part: 0.95),
          SkeletonLine(style: style, part: 0.55),
        ],
      ),
      trailing: const SizedBox(width: 18),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      dense: true,
    );
  }
}
