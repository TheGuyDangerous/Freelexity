import 'package:material_ui/material_ui.dart';

import '../../common/skeleton/skeleton_box.dart';
import '../../common/skeleton/soft_swap.dart';
import 'site_favicon.dart';

class FaviconStack extends StatelessWidget {
  final List<Map<String, dynamic>> searchResults;
  final int missing;

  const FaviconStack({
    super.key,
    required this.searchResults,
    this.missing = 0,
  });

  @override
  Widget build(BuildContext context) {
    final count = searchResults.length + missing;

    return SizedBox(
      width: 40,
      height: 24,
      child: Stack(
        children: [
          for (var i = 0; i < count && i < 2; i++)
            PositionedDirectional(
              start: i * 15.0,
              child: SoftSwap(
                child: i < searchResults.length
                    ? SiteFavicon.ofSource(searchResults[i])
                    : const SkeletonBox(width: 24, height: 24, radius: 12),
              ),
            ),
        ],
      ),
    );
  }
}
