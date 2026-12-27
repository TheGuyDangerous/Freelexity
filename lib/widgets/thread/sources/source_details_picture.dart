import 'package:material_ui/material_ui.dart';

import 'source_picture.dart';

class SourceDetailsPicture extends StatelessWidget {
  final Map<String, dynamic> source;

  const SourceDetailsPicture({super.key, required this.source});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: SourcePicture(
        address: source['picture'] as String?,
        isVideo: source['isVideo'] == true,
        width: 192,
        height: 108,
      ),
    );
  }
}
