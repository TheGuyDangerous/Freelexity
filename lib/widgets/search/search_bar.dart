import 'package:material_ui/material_ui.dart';

import '../../services/photo/picked_image.dart';
import 'bar/search_bar_buttons.dart';
import 'bar/search_field.dart';

class CustomSearchBar extends StatelessWidget {
  final Widget? modelButton;
  final TextEditingController controller;
  final bool isListening;
  final bool isProcessingVoice;
  final bool useWhisperModel;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onListenPressed;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<ImagePickSource>? onPhotoSearch;

  const CustomSearchBar({
    super.key,
    this.modelButton,
    required this.controller,
    required this.isListening,
    required this.useWhisperModel,
    required this.onSubmitted,
    required this.onListenPressed,
    this.focusNode,
    this.isProcessingVoice = false,
    this.onChanged,
    this.onPhotoSearch,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: SearchField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: modelButton,
                ),
              ),
              ListenableBuilder(
                listenable: controller,
                builder: (context, _) => SearchBarButtons(
                  hasText: controller.text.isNotEmpty,
                  isListening: isListening,
                  isProcessingVoice: isProcessingVoice,
                  useWhisperModel: useWhisperModel,
                  onSend: () => onSubmitted(controller.text),
                  onListenPressed: onListenPressed,
                  onPhotoSearch: onPhotoSearch,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
