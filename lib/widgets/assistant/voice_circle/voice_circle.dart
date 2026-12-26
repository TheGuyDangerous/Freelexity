import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../utils/constants.dart';
import 'voice_circle_mode.dart';
import 'voice_circle_state.dart';

class VoiceCircle extends StatefulWidget {
  static const double defaultSize = 120;
  static const Color deepBlue = Color(0xFF0066FF);

  final VoiceCircleMode mode;
  final double level;
  final double size;
  final double intensity;
  final VoidCallback? onTap;

  const VoiceCircle({
    super.key,
    required this.mode,
    this.level = 0,
    this.size = defaultSize,
    this.intensity = 1,
    this.onTap,
  });

  static String semanticLabelFor(VoiceCircleMode mode, AppLocalizations l10n) {
    switch (mode) {
      case VoiceCircleMode.idle:
        return l10n.assistantCircleIdle(AppConstants.appName);
      case VoiceCircleMode.listening:
        return l10n.assistantCircleListening;
      case VoiceCircleMode.processing:
        return l10n.assistantCircleProcessing;
      case VoiceCircleMode.responding:
        return l10n.assistantCircleResponding;
    }
  }

  static double pulseScale(
    VoiceCircleMode mode,
    double t, {
    double intensity = 1,
  }) {
    final eased = Curves.easeInOut.transform(t.clamp(0.0, 1.0));
    switch (mode) {
      case VoiceCircleMode.idle:
        return 1 - 0.04 * intensity + 0.04 * intensity * eased;
      case VoiceCircleMode.responding:
        return 1 - 0.05 * intensity + 0.10 * intensity * eased;
      case VoiceCircleMode.listening:
      case VoiceCircleMode.processing:
        return 1.0;
    }
  }

  @override
  State<VoiceCircle> createState() => VoiceCircleState();
}
