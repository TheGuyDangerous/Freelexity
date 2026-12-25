import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../screens/search/voice_input_controller.dart';
import '../../utils/constants.dart';

/// Says above the search bar why voice input ended without words.
class VoiceProblemMessage extends StatelessWidget {
  const VoiceProblemMessage({
    super.key,
    required this.problem,
    required this.onDismissed,
  });

  final VoiceInputProblem problem;
  final VoidCallback onDismissed;

  static String textFor(VoiceInputProblem problem, AppLocalizations l10n) =>
      switch (problem) {
        VoiceInputProblem.permissionDenied =>
          l10n.voiceProblemPermission(AppConstants.appName),
        VoiceInputProblem.unavailable => l10n.voiceProblemUnavailable,
        VoiceInputProblem.nothingHeard => l10n.voiceProblemNothingHeard,
        VoiceInputProblem.failed => l10n.voiceProblemFailed,
        VoiceInputProblem.transcriptionFailed => l10n.voiceProblemTranscription,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      child: Row(
        children: [
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              textFor(problem, context.l10n),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          IconButton(
            tooltip: context.l10n.messageDismiss,
            icon: const Icon(Icons.close, size: 18),
            onPressed: onDismissed,
          ),
        ],
      ),
    );
  }
}
