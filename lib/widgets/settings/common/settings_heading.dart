import 'package:material_ui/material_ui.dart';

import 'muted_style.dart';

class SettingsHeading extends StatelessWidget {
  final String text;

  const SettingsHeading(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 28, 16, 8),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: mutedStyle(
            theme,
            theme.textTheme.titleMedium,
          )?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
