import 'package:material_ui/material_ui.dart';

import 'glass_bar_button.dart';
import 'native_part.dart';
import 'native_touches.dart';

class GlassButtonBar extends StatelessWidget {
  static const double height = 48;
  static const double _buttonWidth = 50;

  final List<GlassBarButton> buttons;

  const GlassButtonBar({super.key, required this.buttons});

  void _press(Object? pressed) {
    if (pressed is! List<Object?>) return;
    final button = buttons[pressed.first! as int];
    final item = pressed.last;
    if (item is int) {
      button.menu[item].value();
    } else {
      button.onPressed?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _buttonWidth * buttons.length,
      height: height,
      child: NativePart(
        type: 'buttonBar',
        look: {
          'buttons': [for (final button in buttons) button.look],
        },
        touches: NativeTouches.all,
        onChanged: _press,
      ),
    );
  }
}
