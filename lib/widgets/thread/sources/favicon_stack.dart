import 'package:material_ui/material_ui.dart';

import '../../../models/search_result.dart';
import 'site_favicon.dart';

class FaviconStack extends StatelessWidget {
  final List<Map<String, dynamic>> searchResults;

  const FaviconStack({super.key, required this.searchResults});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 24,
      child: Stack(
        children: [
          for (var i = 0; i < searchResults.length && i < 2; i++)
            PositionedDirectional(
              start: i * 15.0,
              child: SiteFavicon(site: siteOf(searchResults[i])),
            ),
        ],
      ),
    );
  }
}
