import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';

/// Closes the on-screen keyboard, if a text field has it open.
///
/// The field also loses its place in the focus history, so the keyboard does
/// not come back by itself after a pushed screen is popped.
void dismissKeyboard() {
  final focus = FocusManager.instance.primaryFocus;
  if (focus is! FocusScopeNode) focus?.unfocus();
}

/// Gives every text field below it the ways to close the keyboard that iPhone
/// users expect. iOS has no back button, so without this the keyboard stays up
/// for good and hides the navigation bar.
///
/// * Touching anything outside the field closes it. The touch still reaches
///   whatever is under it.
/// * Swiping down from the field closes it. Scroll views below handle the rest
///   with [ScrollViewKeyboardDismissBehavior.onDrag].
/// * On iOS a bar with a "Hide keyboard" button sits on top of the keyboard.
///   Android has that button on the keyboard or in the navigation bar already.
///
/// It is installed once, in `MaterialApp.builder`, so screens and fields need
/// no code of their own.
class KeyboardDismisser extends StatefulWidget {
  const KeyboardDismisser({super.key, required this.child});

  final Widget child;

  /// Height of the bar with the "Hide keyboard" button.
  static const double barHeight = 44;

  /// Bottom insets up to this height are the shortcut bar of a hardware
  /// keyboard, which hides nothing and needs no button.
  static const double _shortcutBarHeight = 120;

  /// How far down a swipe must go before the keyboard closes.
  static const double _swipeDistance = 32;

  @override
  State<KeyboardDismisser> createState() => _KeyboardDismisserState();
}

class _KeyboardDismisserState extends State<KeyboardDismisser> {
  /// The finger that may be swiping down from the focused field.
  int? _pointer;
  Offset _start = Offset.zero;
  Duration _startTime = Duration.zero;
  bool _moved = false;
  double _fieldBottom = 0;

  void _onPointerDown(PointerDownEvent event) {
    _pointer = null;
    final field = _focusedField();
    if (field == null) return;
    // With text selected, the finger may be dragging a selection handle.
    if (!field.textEditingValue.selection.isCollapsed) return;

    final box = field.context.findRenderObject();
    if (box is! RenderBox || !box.attached) return;
    final bounds = box.localToGlobal(Offset.zero) & box.size;
    // Everything else outside the field already closed the keyboard. What is
    // left there is the field's own handles and menu.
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
      // A finger that rested first is placing the cursor, not swiping.
      if (event.timeStamp - _startTime >= kLongPressTimeout) {
        _pointer = null;
        return;
      }
    }
    // The swipe must leave the field, so scrolling a long text inside the
    // field does not close the keyboard.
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
    // Follows the keyboard's own animation, so the bar slides in with it.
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
            // The bar counts as part of the keyboard, so nothing is under it.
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
