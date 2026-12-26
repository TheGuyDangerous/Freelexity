import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../models/voice_assistant_models.dart';
import '../../screens/assistant/controller/voice_assistant_controller.dart';

class AssistantStatusText extends StatelessWidget {
  final VoiceAssistantController controller;

  const AssistantStatusText({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final transcript = controller.transcript;
    final showTranscript = transcript.isNotEmpty && controller.answer == null;
    final hint = _hint(context.l10n);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showTranscript)
          Text(
            transcript,
            key: const ValueKey('assistant-transcript'),
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(color: Colors.white),
          ),
        if (hint != null)
          Padding(
            padding: EdgeInsets.only(top: showTranscript ? 6 : 0),
            child: Text(
              hint,
              key: const ValueKey('assistant-hint'),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.white70,
              ),
            ),
          ),
      ],
    );
  }

  String? _hint(AppLocalizations l10n) {
    switch (controller.status) {
      case VoiceAssistantStatus.idle:
        return controller.answer == null ? l10n.assistantHintIdle : null;
      case VoiceAssistantStatus.listening:
        return controller.transcript.isEmpty
            ? l10n.assistantHintListening
            : null;
      case VoiceAssistantStatus.processing:
        return _processingHint(l10n);
      case VoiceAssistantStatus.responding:
      case VoiceAssistantStatus.error:
        return null;
    }
  }

  String _processingHint(AppLocalizations l10n) {
    switch (controller.processingStep) {
      case ProcessingStep.transcribing:
        return l10n.assistantHintTranscribing;
      case ProcessingStep.summarizing:
        return l10n.assistantHintSummarizing;
      case ProcessingStep.searching:
      case null:
        return l10n.assistantHintSearching;
    }
  }
}
