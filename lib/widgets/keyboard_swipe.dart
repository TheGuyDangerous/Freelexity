import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'keyboard_dismisser.dart';

class KeyboardSwipe {
  static const double _distance = 32;

  int? _pointer;
  Offset _start = Offset.zero;
  Duration _startTime = Duration.zero;
  bool _moved = false;
  double _fieldBottom = 0;

  void start(PointerDownEvent event) {
    _pointer = null;
    final field = FocusManager.instance.primaryFocus?.context
        ?.findAncestorStateOfType<EditableTextState>();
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

  void move(PointerMoveEvent event) {
    if (event.pointer != _pointer) return;
    final delta = event.position - _start;
    if (!_moved && delta.distance > kTouchSlop) {
      _moved = true;
      final isPlacingCursor = event.timeStamp - _startTime >= kLongPressTimeout;
      if (isPlacingCursor) {
        _pointer = null;
        return;
      }
    }

    final isDown = delta.dy >= _distance && delta.dy > delta.dx.abs();
    final hasLeftField = event.position.dy > _fieldBottom;
    if (isDown && hasLeftField) {
      _pointer = null;
      dismissKeyboard();
    }
  }
}
