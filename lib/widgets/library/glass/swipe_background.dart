import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoColors;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

class SwipeBackground extends StatelessWidget {
  const SwipeBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: CupertinoColors.systemRed.resolveFrom(context),
      alignment: AlignmentDirectional.centerEnd,
      padding: const EdgeInsetsDirectional.only(end: 24),
      child: const Icon(Iconsax.trash, color: Colors.white),
    );
  }
}
