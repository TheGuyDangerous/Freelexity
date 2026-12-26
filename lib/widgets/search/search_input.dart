import 'package:material_ui/material_ui.dart';

import '../../screens/search/voice/voice_input_controller.dart';
import '../../services/photo/picked_image.dart';
import '../model_picker/model_button.dart';
import '../quick_actions/quick_action_host.dart';
import 'search_bar.dart';
import 'voice_problem_message.dart';

class SearchInput extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoiceInputController voice;
  final VoidCallback onSearch;
  final VoidCallback onListenPressed;
  final ValueChanged<ImagePickSource> onPhotoSearch;

  const SearchInput({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.voice,
    required this.onSearch,
    required this.onListenPressed,
    required this.onPhotoSearch,
  });

  void _stopVoice() {
    voice.cancel();
    voice.clearProblem();
  }

  @override
  Widget build(BuildContext context) {
    final canReadPhotos = QuickActionHost.maybeOf(context) != null;

    return ListenableBuilder(
      listenable: voice,
      builder: (context, _) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (voice.problem != null)
            VoiceProblemMessage(
              problem: voice.problem!,
              onDismissed: voice.clearProblem,
            ),
          Flexible(
            child: CustomSearchBar(
              modelButton: const ModelButton(),
              controller: controller,
              focusNode: focusNode,
              isListening: voice.isListening,
              isProcessingVoice: voice.isProcessing,
              useWhisperModel: voice.useWhisper,
              onChanged: (_) => _stopVoice(),
              onSubmitted: (_) => onSearch(),
              onListenPressed: onListenPressed,
              onPhotoSearch: canReadPhotos ? onPhotoSearch : null,
            ),
          ),
        ],
      ),
    );
  }
}
