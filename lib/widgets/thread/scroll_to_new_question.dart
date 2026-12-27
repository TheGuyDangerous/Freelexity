import 'package:material_ui/material_ui.dart';

import '../../utils/reduced_motion.dart';

class ScrollToNewQuestion extends StatefulWidget {
  final bool isNew;
  final Widget child;

  const ScrollToNewQuestion({
    super.key,
    required this.isNew,
    required this.child,
  });

  @override
  State<ScrollToNewQuestion> createState() => _ScrollToNewQuestionState();
}

class _ScrollToNewQuestionState extends State<ScrollToNewQuestion> {
  @override
  void initState() {
    super.initState();
    if (widget.isNew) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollHere());
    }
  }

  void _scrollHere() {
    if (!mounted) return;
    Scrollable.ensureVisible(
      context,
      duration: Duration(milliseconds: isMotionReduced(context) ? 0 : 400),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
