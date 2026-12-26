import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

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
        VoiceInputProblem.permissionDenied => l10n.voiceProblemPermission(
          AppConstants.appName,
        ),
        VoiceInputProblem.unavailable => l10n.voiceProblemUnavailable,
        VoiceInputProblem.nothingHeard => l10n.voiceProblemNothingHeard,
        VoiceInputProblem.failed => l10n.voiceProblemFailed,
        VoiceInputProblem.transcriptionFailed => l10n.voiceProblemTranscription,
      };

  /// The page of this app in the iOS Settings app. Android has no such link.
  static final _appSettings = Uri.parse('app-settings:');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // iOS asks for a permission only once. After that it takes the Settings.
    final canOpenSettings =
        problem == VoiceInputProblem.permissionDenied &&
        theme.platform == TargetPlatform.iOS;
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
          if (canOpenSettings)
            TextButton(
              onPressed: () => launchUrl(_appSettings),
              child: Text(context.l10n.voiceProblemOpenSettings),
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
