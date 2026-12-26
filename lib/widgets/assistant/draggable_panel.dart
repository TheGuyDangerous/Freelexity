import 'package:material_ui/material_ui.dart';

import '../../services/voice_assistant/settings/assistant_settings.dart';

class DraggablePanel extends StatefulWidget {
  final double position;
  final ValueChanged<double>? onMoved;
  final Widget Function(
    BuildContext context,
    GestureDragUpdateCallback onDrag,
    GestureDragEndCallback onDragEnd,
  )
  builder;

  const DraggablePanel({
    super.key,
    required this.position,
    required this.builder,
    this.onMoved,
  });

  @override
  State<DraggablePanel> createState() => _DraggablePanelState();
}

class _DraggablePanelState extends State<DraggablePanel> {
  final _panelKey = GlobalKey();
  late double _position = widget.position;
  double _areaHeight = 0;

  void _drag(DragUpdateDetails details) {
    final panelHeight = _panelKey.currentContext?.size?.height ?? 0;
    final room = _areaHeight - panelHeight;
    if (room <= 0) return;
    final moved = _position + 2 * details.delta.dy / room;
    setState(
      () => _position = moved.clamp(
        AssistantSettings.top,
        AssistantSettings.bottom,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _areaHeight = constraints.maxHeight;
        return Align(
          key: const ValueKey('assistant-panel'),
          alignment: Alignment(0, _position),
          child: KeyedSubtree(
            key: _panelKey,
            child: widget.builder(
              context,
              _drag,
              (_) => widget.onMoved?.call(_position),
            ),
          ),
        );
      },
    );
  }
}
