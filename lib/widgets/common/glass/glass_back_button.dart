import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import 'glass_icon_button.dart';
import 'glass_symbols.dart';

class GlassBackButton extends StatelessWidget {
  static Widget? get inBar =>
      LiquidGlass.isAvailable ? const GlassBackButton() : null;

  const GlassBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassIconButton(
      symbol: GlassSymbols.back,
      label: MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: () => Navigator.of(context).maybePop(),
      fallback: const BackButton(),
    );
  }
}
