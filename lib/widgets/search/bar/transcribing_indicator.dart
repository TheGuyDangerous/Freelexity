import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoActivityIndicator;
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../utils/liquid_glass.dart';

class TranscribingIndicator extends StatelessWidget {
  const TranscribingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.searchTranscribing;

    return Padding(
      padding: EdgeInsets.all(LiquidGlass.isAvailable ? 12 : 14),
      child: SizedBox.square(
        dimension: 20,
        child: LiquidGlass.isAvailable
            ? Semantics(label: label, child: const CupertinoActivityIndicator())
            : CircularProgressIndicator(strokeWidth: 2, semanticsLabel: label),
      ),
    );
  }
}
