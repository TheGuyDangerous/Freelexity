import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/l10n.dart';
import '../../screens/search/voice/voice_input_status.dart';
import '../../utils/constants.dart';
import '../../utils/liquid_glass.dart';
import 'glass_voice_problem.dart';

class VoiceProblemMessage extends StatelessWidget {
  static final _appSettings = Uri.parse('app-settings:');

  final VoiceInputProblem problem;
  final VoidCallback onDismissed;

  const VoiceProblemMessage({
    super.key,
    required this.problem,
    required this.onDismissed,
  });

  static String textFor(VoiceInputProblem problem, AppLocalizations l10n) =>
      switch (problem) {
        VoiceInputProblem.permissionDenied => l10n.voiceProblemPermission(
          AppConstants.appName,
        ),
        VoiceInputProblem.unavailable => l10n.voiceProblemUnavailable,
        VoiceInputProblem.nothingHeard => l10n.voiceProblemNothingHeard,
        VoiceInputProblem.failed => l10n.voiceProblemFailed,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canOpenSettings =
        problem == VoiceInputProblem.permissionDenied &&
        theme.platform == TargetPlatform.iOS;
    void openSettings() => launchUrl(_appSettings);
    final text = textFor(problem, context.l10n);

    return Semantics(
      liveRegion: true,
      child: LiquidGlass.isAvailable
          ? GlassVoiceProblem(
              text: text,
              onOpenSettings: canOpenSettings ? openSettings : null,
              onDismissed: onDismissed,
            )
          : Row(
              children: [
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    text,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (canOpenSettings)
                  TextButton(
                    onPressed: openSettings,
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
