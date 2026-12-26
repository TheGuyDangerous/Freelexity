import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';

void dismissKeyboard() {
  final focus = FocusManager.instance.primaryFocus;
  if (focus is! FocusScopeNode) focus?.unfocus();
}

class KeyboardDismisser extends StatefulWidget {
  const KeyboardDismisser({super.key, required this.child});

  final Widget child;

  static const double barHeight = 44;

  static const double _shortcutBarHeight = 120;

  static const double _swipeDistance = 32;

  @override
  State<KeyboardDismisser> createState() => _KeyboardDismisserState();
}

class _KeyboardDismisserState extends State<KeyboardDismisser> {
  int? _pointer;
  Offset _start = Offset.zero;
  Duration _startTime = Duration.zero;
  bool _moved = false;
  double _fieldBottom = 0;

  void _onPointerDown(PointerDownEvent event) {
    _pointer = null;
    final field = _focusedField();
    if (field == null) return;
    if (!field.textEditingValue.selection.isCollapsed) return;

    final box = field.context.findRenderObject();
    if (box is! RenderBox || !box.attached) return;
    final bounds = box.localToGlobal(Offset.zero) & box.size;
    if (!bounds.inflate(kTouchSlop).contains(event.position)) return;

    _pointer = event.pointer;
    _start = event.position;
    _startTime = event.timeStamp;
    _moved = false;
    _fieldBottom = bounds.bottom;
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (event.pointer != _pointer) return;
    final delta = event.position - _start;
    if (!_moved && delta.distance > kTouchSlop) {
      _moved = true;
      if (event.timeStamp - _startTime >= kLongPressTimeout) {
        _pointer = null;
        return;
      }
    }
    if (delta.dy >= KeyboardDismisser._swipeDistance &&
        delta.dy > delta.dx.abs() &&
        event.position.dy > _fieldBottom) {
      _pointer = null;
      dismissKeyboard();
    }
  }

  EditableTextState? _focusedField() => FocusManager
      .instance
      .primaryFocus
      ?.context
      ?.findAncestorStateOfType<EditableTextState>();

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    final bar = Theme.of(context).platform == TargetPlatform.iOS
        ? (keyboard - KeyboardDismisser._shortcutBarHeight).clamp(
            0.0,
            KeyboardDismisser.barHeight,
          )
        : 0.0;

    return Actions(
      actions: <Type, Action<Intent>>{
        EditableTextTapOutsideIntent:
            CallbackAction<EditableTextTapOutsideIntent>(
              onInvoke: (intent) {
                intent.focusNode.unfocus();
                return null;
              },
            ),
      },
      child: Listener(
        onPointerDown: _onPointerDown,
        onPointerMove: _onPointerMove,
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
                child: const _HideKeyboardBar(),
              ),
          ],
        ),
      ),
    );
  }
}

class _HideKeyboardBar extends StatelessWidget {
  const _HideKeyboardBar();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minHeight: KeyboardDismisser.barHeight,
          maxHeight: KeyboardDismisser.barHeight,
          child: SafeArea(
            top: false,
            bottom: false,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Semantics(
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
                        color: colors.onSurfaceVariant,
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
