import 'package:freelexity/screens/search/voice/voice_input_status.dart';
import 'package:freelexity/widgets/model_picker/model_button.dart';
import 'package:freelexity/widgets/search/search_bar.dart';
import 'package:freelexity/widgets/search/voice_problem_message.dart';
import 'package:material_ui/material_ui.dart';

class SearchBoxes extends StatelessWidget {
  const SearchBoxes({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 80),
        children: [
          VoiceProblemMessage(
            problem: VoiceInputProblem.permissionDenied,
            onDismissed: () {},
          ),
          for (final (text, isListening, isProcessing) in [
            ('', false, false),
            ('', true, false),
            ('How fast can a', true, false),
            ('', false, true),
            ('How fast can a jaguar run?', false, false),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: CustomSearchBar(
                modelButton: const ModelButton(),
                controller: TextEditingController(text: text),
                isListening: isListening,
                isProcessingVoice: isProcessing,
                onSubmitted: (_) {},
                onListenPressed: () {},
                onPhotoSearch: (_) {},
              ),
            ),
        ],
      ),
    );
  }
}
