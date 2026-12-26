import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

import 'shimmer_box.dart';
import 'shimmer_card.dart';
import '../sources/sources_shimmer.dart';

class LoadingShimmer extends StatelessWidget {
  final bool isDarkMode;

  const LoadingShimmer({super.key, required this.isDarkMode});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      child: Shimmer.fromColors(
        baseColor: isDarkMode
            ? colors.surfaceContainerHighest
            : colors.surfaceContainer,
        highlightColor: isDarkMode
            ? colors.surfaceContainerHigh
            : colors.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SourcesShimmer(),
            const ShimmerCard(
              margin: EdgeInsets.all(16),
              children: [
                ShimmerBox(width: 100, height: 20),
                ShimmerBox(width: double.infinity, height: 100),
              ],
            ),
            for (var i = 0; i < 5; i++)
              const ShimmerCard(
                margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                children: [
                  ShimmerBox(width: double.infinity, height: 20),
                  ShimmerBox(width: double.infinity, height: 16),
                  ShimmerBox(width: 100, height: 30, radius: 15),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
