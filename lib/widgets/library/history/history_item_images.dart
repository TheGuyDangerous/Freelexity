import 'package:material_ui/material_ui.dart';

import 'history_thumbnail.dart';

class HistoryItemImages extends StatelessWidget {
  final Object? images;
  final EdgeInsetsGeometry margin;

  const HistoryItemImages({
    super.key,
    required this.images,
    this.margin = const EdgeInsets.symmetric(horizontal: 16),
  });

  List<String> _urls() {
    final images = this.images;
    if (images is! List) return [];
    return images
        .whereType<Map<String, dynamic>>()
        .where((image) => image['url'] != null)
        .map((image) => (image['thumbnail'] ?? image['url']) as String)
        .take(3)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final urls = _urls();
    if (urls.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 120,
      margin: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: urls.length,
          itemBuilder: (context, index) => HistoryThumbnail(url: urls[index]),
        ),
      ),
    );
  }
}
