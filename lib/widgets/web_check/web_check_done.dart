import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

class WebCheckDone extends StatelessWidget {
  const WebCheckDone({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isStill = MediaQuery.disableAnimationsOf(context);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: isStill ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 350),
      builder: (context, shown, tick) => ColoredBox(
        color: colors.surfaceContainer.withValues(alpha: shown),
        child: Transform.scale(
          scale: Curves.easeOutBack.transform(shown),
          child: tick,
        ),
      ),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Iconsax.tick_circle,
            size: 48,
            color: colors.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}
