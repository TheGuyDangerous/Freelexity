import 'package:material_ui/material_ui.dart';

import '../loading/shimmer_box.dart';

class SourcesShimmer extends StatelessWidget {
  const SourcesShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      margin: const EdgeInsets.all(16),
      child: Row(
        spacing: 8,
        children: List.generate(
          3,
          (_) => const ShimmerBox(width: 100, height: 30, radius: 15),
        ),
      ),
    );
  }
}
