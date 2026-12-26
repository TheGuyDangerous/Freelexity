import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/voice_answer.dart';
import '../../services/voice_assistant/assistant_handoff.dart';
import '../../services/voice_assistant/assistant_launch.dart';
import '../../services/voice_assistant/assistant_platform_bridge.dart';
import '../../services/voice_assistant/question_handoff.dart';
import '../../services/voice_assistant/settings/assistant_settings.dart';
import '../../services/voice_assistant/settings/assistant_settings_store.dart';
import 'answer_thread.dart';
import 'assistant_app_state.dart';
import 'controller/voice_assistant_controller.dart';

class AssistantApp extends StatefulWidget {
  final AssistantLaunch launch;
  final VoiceAssistantController controller;
  final AssistantPlatformBridge bridge;
  final AssistantSettings settings;
  final AssistantHandoff handoff;
  final QuestionHandoff questionHandoff;
  final AssistantSettingsStore settingsStore;
  final Future<void> Function(String url) openUrl;
  final Widget Function(VoiceAnswer answer) threadBuilder;

  const AssistantApp({
    super.key,
    required this.launch,
    required this.controller,
    required this.bridge,
    this.settings = const AssistantSettings(),
    this.handoff = const AssistantHandoff(),
    this.questionHandoff = const QuestionHandoff(),
    this.settingsStore = const AssistantSettingsStore(),
    this.openUrl = _openInBrowser,
    this.threadBuilder = AnswerThread.new,
  });

  static Future<void> _openInBrowser(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  State<AssistantApp> createState() => AssistantAppState();
}
