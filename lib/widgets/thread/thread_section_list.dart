import 'package:material_ui/material_ui.dart';

import '../../screens/thread/answer_reader.dart';
import '../../screens/thread/thread_controller.dart';
import '../model_picker/ask_for_model.dart';
import 'thread_section_widget.dart';

class ThreadSectionList extends StatelessWidget {
  final ThreadController controller;
  final AnswerReader reader;

  const ThreadSectionList({
    super.key,
    required this.controller,
    required this.reader,
  });

  Future<void> _withModel(BuildContext context, VoidCallback ask) async {
    if (await askForModel(context) && context.mounted) ask();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([controller, reader]),
      builder: (context, child) => ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.only(top: 8),
        children: [
          for (final section in controller.sections)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ThreadSectionWidget(
                  section: section,
                  onFollowUpSelected: (question) => _withModel(
                    context,
                    () => controller.ask(context, question),
                  ),
                  onRetry: () => _withModel(
                    context,
                    () => controller.search(context, section),
                  ),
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
