import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/assistant/assistant_settings_controller.dart';
import '../../../../services/voice_assistant/speaking/system_voices.dart';
import '../../../common/glass/glass_menu_item.dart';
import '../../../common/glass/glass_menu_row.dart';
import 'picked_voice.dart';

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
    final l10n = context.l10n;
    final standard = l10n.assistantSettingsVoiceDefault;
    final picked = _pickedVoice();
    final name = picked?.name ?? standard;

    return GlassMenuRow<SystemVoice?>(
      label: l10n.assistantSettingsVoice,
      value: name,
      items: [
        GlassMenuItem(value: null, title: standard, isSelected: picked == null),
        for (final voice in controller.voices)
          GlassMenuItem(
            value: voice,
            title: voice.name,
            locale: voice.locale,
            isSelected: voice == picked,
          ),
      ],
      onSelected: _pick,
      fallback: DropdownButton<SystemVoice?>(
        key: const Key('assistant-voice'),
        isExpanded: true,
        value: picked,
        items: [
          DropdownMenuItem(child: Text(standard)),
          for (final voice in controller.voices)
            DropdownMenuItem(
              value: voice,
              child: Text('$voice', overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: _pick,
      ),
      child: PickedVoice(name),
    );
  }
}
