import 'package:material_ui/material_ui.dart';

import '../../models/answer_source.dart';
import '../../models/voice_answer.dart';
import '../../services/voice_assistant/settings/assistant_settings.dart';
import 'assistant_screen_state.dart';
import 'controller/voice_assistant_controller.dart';

class AssistantScreen extends StatefulWidget {
  final VoiceAssistantController controller;
  final bool autoListen;
  final AssistantSettings settings;
  final VoidCallback onDismiss;
  final ValueChanged<VoiceAnswer>? onOpenAnswer;
  final ValueChanged<AnswerSource>? onOpenSource;
  final VoidCallback? onOpenPermissionSettings;
  final VoidCallback? onOpenApp;
  final ValueChanged<String>? onAskInApp;
  final ValueChanged<double>? onPositionChanged;

  const AssistantScreen({
    super.key,
    required this.controller,
    required this.onDismiss,
    this.autoListen = true,
    this.settings = const AssistantSettings(),
    this.onOpenAnswer,
    this.onOpenSource,
    this.onOpenPermissionSettings,
    this.onOpenApp,
    this.onAskInApp,
    this.onPositionChanged,
  });

  @override
  State<AssistantScreen> createState() => AssistantScreenState();
}
