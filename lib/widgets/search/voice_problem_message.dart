import 'package:flutter/material.dart';

import '../../screens/search/voice_input_controller.dart';

/// Says above the search bar why voice input ended without words.
class VoiceProblemMessage extends StatelessWidget {
  const VoiceProblemMessage({
    super.key,
    required this.problem,
    required this.onDismissed,
  });

  final VoiceInputProblem problem;
  final VoidCallback onDismissed;

  static String textFor(VoiceInputProblem problem) => switch (problem) {
        VoiceInputProblem.permissionDenied =>
          'The microphone is turned off for Freelexity. To search by voice, '
              'allow the microphone and speech recognition for Freelexity in '
              'your phone\'s Settings app.',
        VoiceInputProblem.unavailable =>
          'Voice input is not available on this phone.',
        VoiceInputProblem.nothingHeard =>
          'Did not hear anything. Tap the microphone to try again.',
        VoiceInputProblem.failed => 'Voice input stopped working. Try again.',
        VoiceInputProblem.transcriptionFailed =>
          'Could not turn the recording into text. Check your internet '
              'connection and Groq API key.',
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
              textFor(problem),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Dismiss',
            icon: const Icon(Icons.close, size: 18),
            onPressed: onDismissed,
          ),
        ],
      ),
    );
  }
}
