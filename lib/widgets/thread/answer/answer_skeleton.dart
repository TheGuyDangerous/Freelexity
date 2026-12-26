import 'package:material_ui/material_ui.dart';

import '../../common/skeleton/skeleton_line.dart';
import 'answer_text_style.dart';

class AnswerSkeleton extends StatelessWidget {
  static const List<double> _lines = [1, 0.94, 0.98, 0.6, 1, 0.92, 0.75];

  const AnswerSkeleton({super.key});

  static double heightIn(BuildContext context) =>
      SkeletonLine.heightOf(context, answerTextStyle(Theme.of(context)).p) *
      _lines.length;

  @override
  Widget build(BuildContext context) {
    final style = answerTextStyle(Theme.of(context)).p;

    return Column(
      children: [
        for (final part in _lines) SkeletonLine(style: style, part: part),
      ],
    );
  }
}
