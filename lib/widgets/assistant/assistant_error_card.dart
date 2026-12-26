import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../models/voice_assistant_error.dart';
import '../../utils/constants.dart';

class AssistantErrorCard extends StatelessWidget {
  final VoiceAssistantError error;
  final VoidCallback onRetry;
  final VoidCallback? onOpenPermissionSettings;
  final VoidCallback? onOpenApp;
  final VoidCallback? onAskInApp;

  const AssistantErrorCard({
    super.key,
    required this.error,
    required this.onRetry,
    this.onOpenPermissionSettings,
    this.onOpenApp,
    this.onAskInApp,
  });

  (String, VoidCallback?) _action(AppLocalizations l10n) {
    final openApp = l10n.assistantOpenApp(AppConstants.appName);
    return switch (error.kind) {
      VoiceAssistantErrorKind.permissionDenied => (
        l10n.assistantOpenSettings,
        onOpenPermissionSettings,
      ),
      VoiceAssistantErrorKind.notConfigured => (openApp, onOpenApp),
      VoiceAssistantErrorKind.checkNeeded => (openApp, onAskInApp),
      _ => (l10n.assistantTryAgain, onRetry),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (label, action) = _action(context.l10n);

    return Material(
      key: const ValueKey('assistant-error'),
      color: theme.colorScheme.surface,
      elevation: 6,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(18, 16, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.error_outline, color: theme.colorScheme.error),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(error.message, style: theme.textTheme.bodyLarge),
                ),
              ],
            ),
            if (action != null)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  key: const ValueKey('assistant-error-action'),
                  onPressed: action,
                  child: Text(label),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
