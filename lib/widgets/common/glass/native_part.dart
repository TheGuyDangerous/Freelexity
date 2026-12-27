import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTheme;
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class NativePart extends StatefulWidget {
  final String type;
  final Map<String, Object?> look;
  final ValueChanged<Object?>? onChanged;

  const NativePart({
    super.key,
    required this.type,
    this.look = const {},
    this.onChanged,
  });

  @override
  State<NativePart> createState() => _NativePartState();
}

class _NativePartState extends State<NativePart> {
  static final Set<Factory<OneSequenceGestureRecognizer>> _touches = {
    const Factory<HorizontalDragGestureRecognizer>(
      HorizontalDragGestureRecognizer.new,
    ),
    Factory<LongPressGestureRecognizer>(
      () => LongPressGestureRecognizer(
        duration: const Duration(milliseconds: 150),
      ),
    ),
  };

  MethodChannel? _channel;
  String _shown = '';

  Map<String, Object?> _look() {
    final theme = Theme.of(context);

    return {
      'isDark': theme.brightness == Brightness.dark,
      'isRightToLeft': Directionality.of(context) == TextDirection.rtl,
      'tint': CupertinoTheme.of(context).primaryColor.toARGB32(),
      ...widget.look,
    };
  }

  void _onCreated(int id) {
    _channel = MethodChannel('freelexity/glass/$id')
      ..setMethodCallHandler((call) async {
        _shown = '';
        if (mounted) widget.onChanged?.call(call.arguments);
      });
    _show();
  }

  void _show() {
    final look = _look();
    final encoded = jsonEncode(look);
    if (_channel == null || encoded == _shown) return;
    _shown = encoded;
    _channel!.invokeMethod<void>('show', look);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _show();
  }

  @override
  void didUpdateWidget(NativePart oldWidget) {
    super.didUpdateWidget(oldWidget);
    _show();
  }

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return UiKitView(
      viewType: 'freelexity/glass_${widget.type}',
      creationParams: _look(),
      creationParamsCodec: const StandardMessageCodec(),
      gestureRecognizers: widget.onChanged == null ? null : _touches,
      hitTestBehavior: widget.onChanged == null
          ? PlatformViewHitTestBehavior.transparent
          : PlatformViewHitTestBehavior.opaque,
      onPlatformViewCreated: _onCreated,
    );
  }
}
