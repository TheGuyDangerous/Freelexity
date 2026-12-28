import 'package:flutter/widgets.dart';

import '../../../utils/liquid_glass.dart';
import 'glass_tab.dart';
import 'native_part.dart';
import 'native_touches.dart';

class GlassTabs extends StatelessWidget {
  static const Size _size = Size(290, 83);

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

    return Offstage(
      offstage: MediaQuery.viewInsetsOf(context).bottom > _size.height,
      child: Align(
        heightFactor: 1,
        child: SizedBox.fromSize(
          size: _size,
          child: NativePart(
            type: 'tabs',
            touches: NativeTouches.all,
            look: {
              'tabs': [for (final tab in tabs) tab.look],
              'selected': selected,
            },
            onChanged: (index) => onChanged(index! as int),
          ),
        ),
      ),
    );
  }
}
