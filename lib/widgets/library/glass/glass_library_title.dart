import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../common/glass/glass_button_bar.dart';
import '../toolbar/library_title.dart';

class GlassLibraryTitle extends StatelessWidget {
  final bool isVisible;

  const GlassLibraryTitle({super.key, required this.isVisible});

  @override
  Widget build(BuildContext context) {
    final field = 24 + MediaQuery.textScalerOf(context).scale(26);

    return Container(
      height: isVisible
          ? GlassButtonBar.height
          : max(GlassButtonBar.height, field),
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsetsDirectional.only(start: 4, end: 116),
      alignment: AlignmentDirectional.centerStart,
      child: isVisible
          ? Semantics(header: true, child: const LibraryTitle())
          : null,
    );
  }
}
