import 'package:flutter/widgets.dart';

import '../../../utils/liquid_glass.dart';
import 'glass_tab.dart';
import 'glass_tabs_width.dart';
import 'native_part.dart';
import 'native_touches.dart';

class GlassTabs extends StatelessWidget {
  static const double _height = 72;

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
      offstage: MediaQuery.viewInsetsOf(context).bottom > _height,
      child: Align(
        heightFactor: 1,
        child: SizedBox(
          width: glassTabsWidth(context, tabs.map((tab) => tab.title)),
          height: _height,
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
