import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../models/answer_source.dart';
import '../../models/voice_answer.dart';
import '../../screens/assistant/controller/voice_assistant_controller.dart';
import '../../services/voice_assistant/settings/assistant_settings.dart';
import 'assistant_answer_card.dart';
import 'assistant_error_card.dart';
import 'assistant_status_text.dart';
import 'voice_circle/voice_circle.dart';
import 'voice_circle/voice_circle_mode.dart';

class AssistantPanel extends StatelessWidget {
  final VoiceAssistantController controller;
  final AssistantSettings settings;
  final GestureDragUpdateCallback onDrag;
  final GestureDragEndCallback onDragEnd;
  final VoidCallback onDismiss;
  final ValueChanged<VoiceAnswer> onOpenAnswer;
  final ValueChanged<AnswerSource>? onOpenSource;
  final VoidCallback? onOpenPermissionSettings;
  final VoidCallback? onOpenApp;
  final ValueChanged<String>? onAskInApp;

  const AssistantPanel({
    super.key,
    required this.controller,
    required this.settings,
    required this.onDrag,
    required this.onDragEnd,
    required this.onDismiss,
    required this.onOpenAnswer,
    this.onOpenSource,
    this.onOpenPermissionSettings,
    this.onOpenApp,
    this.onAskInApp,
  });

  @override
  Widget build(BuildContext context) {
    final answer = controller.answer;
    final error = controller.error;

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (error != null)
            AssistantErrorCard(
              error: error,
              onRetry: controller.startListening,
              onOpenPermissionSettings: onOpenPermissionSettings,
              onOpenApp: onOpenApp,
              onAskInApp: () => onAskInApp?.call(controller.transcript),
            )
          else if (answer != null)
            AssistantAnswerCard(
              answer: answer,
              onOpenInApp: () => onOpenAnswer(answer),
              onOpenSource: onOpenSource,
            ),
          const SizedBox(height: 20),
          AssistantStatusText(controller: controller),
          const SizedBox(height: 16),
          GestureDetector(
            key: const ValueKey('assistant-drag'),
            onVerticalDragUpdate: onDrag,
            onVerticalDragEnd: onDragEnd,
            child: VoiceCircle(
              mode: VoiceCircleMode.forStatus(controller.status),
              level: controller.level,
              size: settings.circleSize.diameter,
              intensity: settings.animation.intensity,
              onTap: controller.toggle,
            ),
          ),
          const SizedBox(height: 8),
          IconButton(
            key: const ValueKey('assistant-close'),
            tooltip: context.l10n.dialogClose,
            color: Colors.white70,
            icon: const Icon(Icons.close),
            onPressed: onDismiss,
          ),
        ],
      ),
    );
  }
}
