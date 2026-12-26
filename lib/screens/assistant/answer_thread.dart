import 'package:material_ui/material_ui.dart';

import '../../models/voice_answer.dart';
import '../thread/thread_screen.dart';

class AnswerThread extends StatelessWidget {
  final VoiceAnswer answer;

  const AnswerThread(this.answer, {super.key});

  @override
  Widget build(BuildContext context) {
    return ThreadScreen(
      query: answer.query,
      searchResults: [
        for (final source in answer.sources) source.toSearchResult(),
      ],
      summary: answer.summary,
    );
  }
}
