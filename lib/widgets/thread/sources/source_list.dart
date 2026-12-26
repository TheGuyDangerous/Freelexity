import 'package:material_ui/material_ui.dart';

import '../../common/skeleton/soft_swap.dart';
import '../bouncy_scroll_behavior.dart';
import 'source_card.dart';
import 'source_card_skeleton.dart';

class SourceList extends StatelessWidget {
  final List<Map<String, dynamic>> searchResults;
  final int missing;

  const SourceList({super.key, required this.searchResults, this.missing = 0});

  @override
  Widget build(BuildContext context) {
    final count = searchResults.length;

    return SizedBox(
      height: 40 + MediaQuery.textScalerOf(context).scale(40),
      child: ScrollConfiguration(
        behavior: BouncyScrollBehavior(),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
          itemCount: count + missing,
          separatorBuilder: (context, index) => const SizedBox(width: 10),
          itemBuilder: (context, index) => SoftSwap(
            child: index < count
                ? SourceCard(number: index + 1, source: searchResults[index])
                : SourceCardSkeleton(number: index + 1),
          ),
        ),
      ),
    );
  }
}
