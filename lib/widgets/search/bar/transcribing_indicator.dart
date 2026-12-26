import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';

class TranscribingIndicator extends StatelessWidget {
  const TranscribingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: SizedBox.square(
        dimension: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          semanticsLabel: context.l10n.searchTranscribing,
        ),
      ),
    );
  }
}
