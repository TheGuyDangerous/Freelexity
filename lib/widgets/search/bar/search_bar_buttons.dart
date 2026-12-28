import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoColors;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../services/photo/picked_image.dart';
import '../../../utils/liquid_glass.dart';
import 'photo_search_button.dart';
import '../../common/question/question_button.dart';
import 'transcribing_indicator.dart';

class SearchBarButtons extends StatelessWidget {
  final bool hasText;
  final bool isListening;
  final bool isProcessingVoice;
  final VoidCallback onSend;
  final VoidCallback onListenPressed;
  final ValueChanged<ImagePickSource>? onPhotoSearch;

  const SearchBarButtons({
    super.key,
    required this.hasText,
    required this.isListening,
    required this.isProcessingVoice,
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
          QuestionButton(
            label: l10n.searchStopListening,
            icon: Iconsax.stop_circle,
            color: LiquidGlass.isAvailable
                ? CupertinoColors.systemRed.resolveFrom(context)
                : theme.colorScheme.error,
            onPressed: onListenPressed,
          ),
        if (isProcessingVoice && !isListening) const TranscribingIndicator(),
        if (hasText)
          QuestionButton(
            label: l10n.searchSend,
            icon: Iconsax.send_1,
            color: theme.colorScheme.primary,
            isFilled: true,
            onPressed: onSend,
          ),
        if (isEmpty)
          QuestionButton(
            label: l10n.searchByVoice,
            icon: Iconsax.microphone,
            color: theme.colorScheme.onSurface,
            onPressed: onListenPressed,
          ),
      ],
    );
  }
}
