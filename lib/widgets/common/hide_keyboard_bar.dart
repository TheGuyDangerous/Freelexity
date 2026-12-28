import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../utils/liquid_glass.dart';
import 'glass/glass_icon_button.dart';
import 'keyboard_dismisser.dart';

class HideKeyboardBar extends StatelessWidget {
  const HideKeyboardBar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: LiquidGlass.isAvailable
          ? Colors.transparent
          : theme.colorScheme.surface,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minHeight: KeyboardDismisser.barHeight,
          maxHeight: KeyboardDismisser.barHeight,
          child: SafeArea(
            top: false,
            bottom: false,
            child: Align(
              alignment: AlignmentDirectional.topEnd,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: LiquidGlass.isAvailable ? 16 : 8,
                ),
                child: GlassIconButton(
                  icon: Iconsax.arrow_down_1,
                  label: context.l10n.keyboardHide,
                  onPressed: dismissKeyboard,
                  fallback: Semantics(
                    container: true,
                    button: true,
                    label: context.l10n.keyboardHide,
                    child: InkResponse(
                      onTap: dismissKeyboard,
                      radius: 24,
                      child: SizedBox(
                        width: 56,
                        height: KeyboardDismisser.barHeight,
                        child: Icon(
                          Icons.keyboard_hide_outlined,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
