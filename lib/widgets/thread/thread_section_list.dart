import 'package:material_ui/material_ui.dart';

import '../../screens/thread/answer_reader.dart';
import '../../screens/thread/thread_controller.dart';
import '../../utils/liquid_glass.dart';
import '../../utils/search_times/search_times.dart';
import '../common/skeleton/shimmer.dart';
import 'scroll_to_new_question.dart';
import 'search_times/search_times_card.dart';
import 'thread_section_widget.dart';

class ThreadSectionList extends StatelessWidget {
  final ThreadController controller;
  final AnswerReader reader;

  const ThreadSectionList({
    super.key,
    required this.controller,
    required this.reader,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([controller, reader]),
      builder: (context, child) => Shimmer(
        isActive: controller.hasSkeletons,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding:
              MediaQuery.paddingOf(context) +
              EdgeInsets.only(
                top: 8,
                bottom: LiquidGlass.isAvailable ? 24 : 80,
              ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (SearchTimes.isBuiltIn)
                SearchTimesCard(controller: controller),
              for (final section in controller.sections) ...[
                if (section != controller.sections.first)
                  Divider(color: theme.dividerColor, thickness: 1, height: 32),
                ScrollToNewQuestion(
                  key: ObjectKey(section),
                  isNew:
                      section.isSearching &&
                      section != controller.sections.first,
                  child: ThreadSectionWidget(
                    section: section,
                    controller: controller,
                    onSpeakPressed: reader.toggle,
                    isSpeaking: reader.isSpeaking,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
