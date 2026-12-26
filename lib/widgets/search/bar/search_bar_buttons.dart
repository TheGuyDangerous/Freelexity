import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../services/image_picker_service.dart';
import 'photo_search_button.dart';
import 'transcribing_indicator.dart';

class SearchBarButtons extends StatelessWidget {
  final bool hasText;
  final bool isListening;
  final bool isProcessingVoice;
  final bool useWhisperModel;
  final VoidCallback onSend;
  final VoidCallback onListenPressed;
  final ValueChanged<ImagePickSource>? onPhotoSearch;

  const SearchBarButtons({
    super.key,
    required this.hasText,
    required this.isListening,
    required this.isProcessingVoice,
    required this.useWhisperModel,
    required this.onSend,
    required this.onListenPressed,
    required this.onPhotoSearch,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final isEmpty = !hasText && !isListening && !isProcessingVoice;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isEmpty && onPhotoSearch != null)
          PhotoSearchButton(onSelected: onPhotoSearch!),
        if (isListening)
          IconButton(
            tooltip: l10n.searchStopListening,
            icon: Icon(Iconsax.stop_circle, color: theme.colorScheme.error),
            onPressed: onListenPressed,
          ),
        if (isProcessingVoice && !isListening) const TranscribingIndicator(),
        if (hasText)
          IconButton(
            tooltip: l10n.searchSend,
            icon: Icon(Iconsax.send_1, color: theme.colorScheme.primary),
            onPressed: onSend,
          ),
        if (isEmpty)
          IconButton(
            tooltip: l10n.searchByVoice,
            icon: Icon(
              useWhisperModel ? Iconsax.microphone_2 : Iconsax.microphone,
              color: theme.colorScheme.onSurface,
            ),
            onPressed: onListenPressed,
          ),
      ],
    );
  }
}
