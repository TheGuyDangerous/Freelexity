import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';

class GlassDividers extends StatelessWidget {
  final double indent;
  final List<Widget> children;

  const GlassDividers({super.key, required this.children, this.indent = 16});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0 && LiquidGlass.isAvailable)
            Divider(height: 1, thickness: 0.5, indent: indent, endIndent: 16),
          child,
        ],
      ],
    );
  }
}
