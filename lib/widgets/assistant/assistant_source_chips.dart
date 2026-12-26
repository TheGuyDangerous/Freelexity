import 'package:material_ui/material_ui.dart';

import '../../models/answer_source.dart';

class AssistantSourceChips extends StatelessWidget {
  final List<AnswerSource> sources;
  final ValueChanged<AnswerSource>? onOpenSource;

  const AssistantSourceChips({
    super.key,
    required this.sources,
    this.onOpenSource,
  });

  @override
  Widget build(BuildContext context) {
    final onOpenSource = this.onOpenSource;
    if (sources.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final (index, source) in sources.indexed)
            ActionChip(
              key: ValueKey('assistant-source-$index'),
              avatar: const Icon(Icons.public, size: 16),
              label: Text(
                source.host.isNotEmpty ? source.host : source.title,
                overflow: TextOverflow.ellipsis,
              ),
              tooltip: source.title,
              visualDensity: VisualDensity.compact,
              onPressed: onOpenSource == null
                  ? null
                  : () => onOpenSource(source),
            ),
        ],
      ),
    );
  }
}
