import 'package:material_ui/material_ui.dart';

import '../../screens/thread/answer_reader.dart';
import '../../screens/thread/thread_controller.dart';
import 'disambiguation_info_widget.dart';
import 'thread_section_widget.dart';

class ThreadSectionList extends StatelessWidget {
  final ThreadController controller;
  final AnswerReader reader;
  final Map<String, dynamic>? disambiguationInfo;

  const ThreadSectionList({
    super.key,
    required this.controller,
    required this.reader,
    this.disambiguationInfo,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([controller, reader]),
      builder: (context, child) => ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.only(top: 8),
        children: [
          if (disambiguationInfo != null)
            DisambiguationInfoWidget(disambiguationInfo: disambiguationInfo!),
          for (final section in controller.sections)
            Column(
              children: [
                ThreadSectionWidget(
                  section: section,
                  onFollowUpSelected: (question) =>
                      controller.ask(context, question),
                  onRetry: () => controller.search(context, section),
                  onSpeakPressed: reader.toggle,
                  isSpeaking: reader.isSpeaking,
                ),
                if (section == controller.sections.last)
                  const SizedBox(height: 80)
                else
                  Divider(color: theme.dividerColor, thickness: 1, height: 32),
              ],
            ),
        ],
      ),
    );
  }
}
