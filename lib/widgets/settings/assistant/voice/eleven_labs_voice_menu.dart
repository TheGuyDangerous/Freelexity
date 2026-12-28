import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../services/voice_assistant/speaking/eleven_labs_voice.dart';
import '../../../common/glass/glass_menu_item.dart';
import '../../../common/glass/glass_menu_row.dart';
import 'picked_voice.dart';

class ElevenLabsVoiceMenu extends StatelessWidget {
  final List<ElevenLabsVoice> voices;
  final String? pickedId;
  final ValueChanged<ElevenLabsVoice> onPicked;

  const ElevenLabsVoiceMenu({
    super.key,
    required this.voices,
    required this.pickedId,
    required this.onPicked,
  });

  ElevenLabsVoice? _find(String? id) =>
      voices.where((voice) => voice.id == id).firstOrNull;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hint = l10n.assistantSettingsElevenLabsPick;
    final name = _find(pickedId)?.name ?? hint;

    return GlassMenuRow<ElevenLabsVoice>(
      label: l10n.assistantSettingsVoice,
      value: name,
      items: [
        for (final voice in voices)
          GlassMenuItem(
            value: voice,
            title: voice.name,
            isSelected: voice.id == pickedId,
          ),
      ],
      onSelected: onPicked,
      fallback: DropdownButton<String>(
        key: const Key('elevenlabs-voice'),
        isExpanded: true,
        value: pickedId,
        hint: Text(hint),
        items: [
          for (final voice in voices)
            DropdownMenuItem(
              value: voice.id,
              child: Text(voice.name, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (id) => onPicked(_find(id)!),
      ),
      child: PickedVoice(name),
    );
  }
}
