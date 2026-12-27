import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../services/voice_assistant/settings/assistant_choices.dart';
import '../../../common/glass/glass_segments.dart';

class VoiceEnginePicker extends StatelessWidget {
  final AssistantVoiceEngine selected;
  final ValueChanged<AssistantVoiceEngine> onSelected;

  const VoiceEnginePicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: GlassSegments(
        titles: [context.l10n.assistantSettingsVoiceSystem, 'ElevenLabs'],
        selected: selected.index,
        onChanged: (index) => onSelected(AssistantVoiceEngine.values[index]),
        fallback: SegmentedButton<AssistantVoiceEngine>(
          key: const Key('assistant-voice-engine'),
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: AssistantVoiceEngine.system,
              label: Text(context.l10n.assistantSettingsVoiceSystem),
            ),
            const ButtonSegment(
              value: AssistantVoiceEngine.elevenLabs,
              label: Text('ElevenLabs'),
            ),
          ],
          selected: {selected},
          onSelectionChanged: (values) => onSelected(values.single),
        ),
      ),
    );
  }
}
