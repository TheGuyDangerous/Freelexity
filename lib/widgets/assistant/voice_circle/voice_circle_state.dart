import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import 'animated_voice_circle.dart';
import 'voice_circle.dart';
import 'voice_circle_mode.dart';
import 'voice_circle_motion.dart';

class VoiceCircleState extends State<VoiceCircle>
    with TickerProviderStateMixin {
  late final VoiceCircleMotion _motion = VoiceCircleMotion(this);

  @override
  void initState() {
    super.initState();
    _move(from: null);
  }

  @override
  void didUpdateWidget(VoiceCircle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mode != widget.mode ||
        (oldWidget.intensity == 0) != (widget.intensity == 0)) {
      _move(from: oldWidget.mode);
    }
  }

  void _move({required VoiceCircleMode? from}) {
    if (widget.intensity <= 0) {
      _motion.holdStill(widget.mode);
    } else {
      _motion.change(from: from, to: widget.mode);
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: widget.onTap != null,
      label: VoiceCircle.semanticLabelFor(widget.mode, context.l10n),
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox.square(
          dimension: widget.size,
          child: AnimatedVoiceCircle(
            mode: widget.mode,
            level: widget.level,
            size: widget.size,
            intensity: widget.intensity,
            motion: _motion,
          ),
        ),
      ),
    );
  }
}
