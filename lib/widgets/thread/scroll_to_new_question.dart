import 'package:flutter/rendering.dart';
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
    final question = context.findRenderObject()!;
    final position = Scrollable.of(context).position;
    final place = RenderAbstractViewport.of(question)
        .getOffsetToReveal(question, 0)
        .offset;
    final barHeight = MediaQuery.paddingOf(context).top;
    position.animateTo(
      (place - barHeight).clamp(0, position.maxScrollExtent),
      duration: Duration(milliseconds: isMotionReduced(context) ? 1 : 400),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
