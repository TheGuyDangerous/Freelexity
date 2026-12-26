import 'package:material_ui/material_ui.dart';

import '../bouncy_scroll_behavior.dart';
import 'source_card.dart';

class SourceList extends StatelessWidget {
  final List<Map<String, dynamic>> searchResults;

  const SourceList({super.key, required this.searchResults});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40 + MediaQuery.textScalerOf(context).scale(40),
      child: ScrollConfiguration(
        behavior: BouncyScrollBehavior(),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: searchResults.length,
          itemBuilder: (context, index) => SourceCard(
            number: index + 1,
            source: searchResults[index],
            margin: EdgeInsetsDirectional.only(
              start: index == 0 ? 16 : 8,
              end: index == searchResults.length - 1 ? 10 : 2,
              bottom: 16,
            ),
          ),
        ),
      ),
    );
  }
}
