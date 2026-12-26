import 'package:material_ui/material_ui.dart';

import '../../models/voice_answer.dart';
import '../../models/voice_assistant_models.dart';
import '../../widgets/assistant/assistant_panel.dart';
import '../../widgets/assistant/assistant_scrim.dart';
import '../../widgets/assistant/draggable_panel.dart';
import 'assistant_screen.dart';
import 'controller/assistant_haptics.dart';
import 'controller/voice_assistant_controller.dart';

class AssistantScreenState extends State<AssistantScreen> {
  late final AppLifecycleListener _lifecycle;
  late VoiceAssistantStatus _status = _controller.status;

  VoiceAssistantController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onStatusChanged);
    _lifecycle = AppLifecycleListener(onHide: _controller.cancel);
    if (widget.autoListen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _controller.startListening();
      });
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onStatusChanged);
    _lifecycle.dispose();
    super.dispose();
  }

  void _onStatusChanged() {
    if (_controller.status == _status) return;
    _status = _controller.status;
    if (widget.settings.hapticFeedback) vibrateFor(_status);
  }

  Future<void> _dismiss() async {
    await _controller.cancel();
    widget.onDismiss();
  }

  Future<void> _openAnswer(VoiceAnswer answer) async {
    await _controller.cancel();
    widget.onOpenAnswer?.call(answer);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          AssistantScrim(onTap: _dismiss),
          SafeArea(
            child: DraggablePanel(
              position: widget.settings.position,
              onMoved: widget.onPositionChanged,
              builder: (context, onDrag, onDragEnd) => ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => AssistantPanel(
                  controller: _controller,
                  settings: widget.settings,
                  onDrag: onDrag,
                  onDragEnd: onDragEnd,
                  onDismiss: _dismiss,
                  onOpenAnswer: _openAnswer,
                  onOpenSource: widget.onOpenSource,
                  onOpenPermissionSettings: widget.onOpenPermissionSettings,
                  onOpenApp: widget.onOpenApp,
                  onAskInApp: widget.onAskInApp,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
