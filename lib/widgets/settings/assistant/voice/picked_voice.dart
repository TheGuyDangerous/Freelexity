import 'package:material_ui/material_ui.dart';

class PickedVoice extends StatelessWidget {
  final String name;

  const PickedVoice(this.name, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      alignment: AlignmentDirectional.centerStart,
      padding: const EdgeInsetsDirectional.only(end: 32),
      child: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodyLarge,
      ),
    );
  }
}
