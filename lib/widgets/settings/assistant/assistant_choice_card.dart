import 'package:material_ui/material_ui.dart';

import '../../common/glass/glass_segments.dart';
import '../common/settings_card.dart';
import 'assistant_choice_title.dart';

class AssistantChoiceCard<T extends Object> extends StatelessWidget {
  final Key pickerKey;
  final String title;
  final IconData icon;
  final T selected;
  final Map<T, String> options;
  final ValueChanged<T> onSelected;
  final Widget? footer;

  const AssistantChoiceCard({
    super.key,
    required this.pickerKey,
    required this.title,
    required this.icon,
    required this.selected,
    required this.options,
    required this.onSelected,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final values = options.keys.toList();

    return SettingsCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AssistantChoiceTitle(icon: icon, title: title),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: GlassSegments(
                titles: options.values.toList(),
                selected: values.indexOf(selected),
                onChanged: (index) => onSelected(values[index]),
                fallback: SegmentedButton<T>(
                  key: pickerKey,
                  showSelectedIcon: false,
                  segments: [
                    for (final option in options.entries)
                      ButtonSegment(
                        value: option.key,
                        label: Text(
                          option.value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  selected: {selected},
                  onSelectionChanged: (values) => onSelected(values.single),
                ),
              ),
            ),
            ?footer,
          ],
        ),
      ),
    );
  }
}
