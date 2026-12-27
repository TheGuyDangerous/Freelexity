import 'package:flutter/widgets.dart';

import '../../../utils/liquid_glass.dart';
import 'glass_tab.dart';
import 'native_part.dart';
import 'native_touches.dart';

class GlassTabs extends StatelessWidget {
  static const Size _stacked = Size(320, 83);
  static const Size _inOneLine = Size(480, 64);

  final List<GlassTab> tabs;
  final int selected;
  final ValueChanged<int> onChanged;
  final Widget fallback;

  const GlassTabs({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onChanged,
    required this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    if (!LiquidGlass.isAvailable) return fallback;

    final isNarrow = MediaQuery.sizeOf(context).width < 600;
    final size = isNarrow ? _stacked : _inOneLine;

    return Offstage(
      offstage: MediaQuery.viewInsetsOf(context).bottom > size.height,
      child: Align(
        heightFactor: 1,
        child: SizedBox.fromSize(
          size: size,
          child: NativePart(
            type: 'tabs',
            touches: NativeTouches.all,
            look: {
              'titles': [for (final tab in tabs) tab.title],
              'symbols': [for (final tab in tabs) tab.symbol],
              'selected': selected,
            },
            onChanged: (index) => onChanged(index! as int),
          ),
        ),
      ),
    );
  }
}
