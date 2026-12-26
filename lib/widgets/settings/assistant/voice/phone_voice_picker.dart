import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/assistant/assistant_settings_controller.dart';
import '../../../../services/voice_assistant/speaking/system_voices.dart';

class PhoneVoicePicker extends StatelessWidget {
  final AssistantSettingsController controller;

  const PhoneVoicePicker({super.key, required this.controller});

  SystemVoice? _pickedVoice() {
    final name = controller.settings.voiceName;
    final locale = controller.settings.voiceLocale;
    if (name == null || locale == null) return null;
    final voice = SystemVoice(name: name, locale: locale);
    return controller.voices.contains(voice) ? voice : null;
  }

  void _pick(SystemVoice? voice) {
    controller.change(
      (settings) => voice == null
          ? settings.copyWith(clearVoice: true)
          : settings.copyWith(voiceName: voice.name, voiceLocale: voice.locale),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DropdownButton<SystemVoice?>(
      key: const Key('assistant-voice'),
      isExpanded: true,
      value: _pickedVoice(),
      items: [
        DropdownMenuItem(
          child: Text(context.l10n.assistantSettingsVoiceDefault),
        ),
        for (final voice in controller.voices)
          DropdownMenuItem(
            value: voice,
            child: Text('$voice', overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: _pick,
    );
  }
}
