import 'package:material_ui/material_ui.dart';

import 'web_check_done.dart';

class WebCheckFrame extends StatelessWidget {
  final bool isSolved;
  final Widget child;

  const WebCheckFrame({super.key, required this.isSolved, required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final borderRadius = BorderRadius.circular(16);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: colors.outlineVariant),
        borderRadius: borderRadius,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Colors.white),
            child,
            if (isSolved) const WebCheckDone(),
          ],
        ),
      ),
    );
  }
}
