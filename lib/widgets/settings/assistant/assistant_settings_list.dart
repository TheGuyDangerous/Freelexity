import 'package:material_ui/material_ui.dart';

import '../../../screens/settings/assistant/assistant_settings_controller.dart';
import 'assistant_animation_card.dart';
import 'assistant_haptics_card.dart';
import 'assistant_listen_card.dart';
import 'circle_size_card.dart';
import 'setup/assistant_setup_card.dart';
import 'voice/assistant_voice_card.dart';
import 'voice/voice_engine_card.dart';

class AssistantSettingsList extends StatelessWidget {
  final AssistantSettingsController controller;
  final VoidCallback onOpenPhoneSettings;

  const AssistantSettingsList({
    super.key,
    required this.controller,
    required this.onOpenPhoneSettings,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          AssistantSetupCard(
            isDefaultAssistant: controller.isDefaultAssistant,
            onOpenPhoneSettings: onOpenPhoneSettings,
          ),
          const SizedBox(height: 24),
          AssistantListenCard(controller: controller),
          const SizedBox(height: 12),
          AssistantHapticsCard(controller: controller),
          const SizedBox(height: 12),
          CircleSizeCard(controller: controller),
          const SizedBox(height: 12),
          AssistantAnimationCard(controller: controller),
          const SizedBox(height: 12),
          VoiceEngineCard(controller: controller),
          const SizedBox(height: 12),
          AssistantVoiceCard(controller: controller),
        ],
      ),
    );
  }
}
