import 'package:material_ui/material_ui.dart';

import 'hide_keyboard_bar.dart';
import 'keyboard_dismisser.dart';
import 'keyboard_swipe.dart';

class KeyboardDismisserState extends State<KeyboardDismisser> {
  static const double _shortcutBarHeight = 120;

  final KeyboardSwipe _swipe = KeyboardSwipe();

  double _barHeight(double keyboard) {
    if (Theme.of(context).platform != TargetPlatform.iOS) return 0;
    return (keyboard - _shortcutBarHeight).clamp(
      0,
      KeyboardDismisser.barHeight,
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    final bar = _barHeight(keyboard);

    return Actions(
      actions: {
        EditableTextTapOutsideIntent:
            CallbackAction<EditableTextTapOutsideIntent>(
              onInvoke: (intent) {
                intent.focusNode.unfocus();
                return null;
              },
            ),
      },
      child: Listener(
        onPointerDown: _swipe.start,
        onPointerMove: _swipe.move,
        child: Stack(
          fit: StackFit.expand,
          children: [
            MediaQuery(
              data: media.copyWith(
                viewInsets: media.viewInsets.copyWith(bottom: keyboard + bar),
              ),
              child: widget.child,
            ),
            if (bar > 0)
              Positioned(
                left: 0,
                right: 0,
                bottom: keyboard,
                height: bar,
                child: const HideKeyboardBar(),
              ),
          ],
        ),
      ),
    );
  }
}
