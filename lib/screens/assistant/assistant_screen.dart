import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import '../../models/voice_assistant_models.dart';
import '../../services/voice_assistant/assistant_settings.dart';
import '../../utils/constants.dart';
import '../../widgets/assistant/assistant_answer_card.dart';
import '../../widgets/assistant/voice_circle.dart';
import 'voice_assistant_controller.dart';

/// The translucent overlay the system assistant gesture opens: a dimmed
/// backdrop, the answer or error card, what was heard, and the voice circle.
///
/// Tapping the backdrop or the close button dismisses it; the screen itself
/// only reports that through [onDismiss] (the app closes the activity).
class AssistantScreen extends StatefulWidget {
  const AssistantScreen({
    super.key,
    required this.controller,
    required this.onDismiss,
    this.autoListen = true,
    this.settings = const AssistantSettings(),
    this.onOpenAnswer,
    this.onOpenSource,
    this.onOpenPermissionSettings,
    this.onOpenApp,
    this.onPositionChanged,
  });

  final VoiceAssistantController controller;

  /// Start listening as soon as the overlay is shown.
  final bool autoListen;

  /// Circle size, animation and haptic feedback from the assistant page in
  /// Settings.
  final AssistantSettings settings;

  final VoidCallback onDismiss;

  /// "Open in app" on the answer card.
  final ValueChanged<VoiceAnswer>? onOpenAnswer;

  /// A source chip on the answer card.
  final ValueChanged<AnswerSource>? onOpenSource;

  /// "Open settings" after the microphone permission was denied.
  final VoidCallback? onOpenPermissionSettings;

  /// "Open Freelexity" when API keys still have to be set up.
  final VoidCallback? onOpenApp;

  /// The user dragged the voice circle to a new place (an [Alignment.y]),
  /// for the next time the overlay opens.
  final ValueChanged<double>? onPositionChanged;

  static VoiceCircleMode circleModeFor(VoiceAssistantStatus status) {
    switch (status) {
      case VoiceAssistantStatus.idle:
      case VoiceAssistantStatus.error:
        return VoiceCircleMode.idle;
      case VoiceAssistantStatus.listening:
        return VoiceCircleMode.listening;
      case VoiceAssistantStatus.processing:
        return VoiceCircleMode.processing;
      case VoiceAssistantStatus.responding:
        return VoiceCircleMode.responding;
    }
  }

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  late final AppLifecycleListener _lifecycle;
  late VoiceAssistantStatus _status = _controller.status;

  /// Where the panel sits, as an [Alignment.y]: dragging the circle moves it.
  late double _position = widget.settings.position;
  final _panelKey = GlobalKey();
  double _areaHeight = 0;

  /// Moves the panel with the finger: an [Alignment.y] step of 2 is the
  /// room the panel has to move in.
  void _drag(DragUpdateDetails details) {
    final panel = _panelKey.currentContext?.size?.height ?? 0;
    final room = _areaHeight - panel;
    if (room <= 0) return;
    setState(
      () => _position = (_position + 2 * details.delta.dy / room).clamp(
        AssistantSettings.top,
        AssistantSettings.bottom,
      ),
    );
  }

  VoiceAssistantController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onStatusChanged);
    // Leaving the overlay (home button, another app) ends the session so
    // the mic and the voice do not keep running in the background.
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

  /// A short vibration when the microphone opens, the answer arrives or
  /// something fails, unless it is turned off in Settings.
  void _onStatusChanged() {
    final status = _controller.status;
    if (status == _status) return;
    _status = status;
    if (!widget.settings.hapticFeedback) return;
    switch (status) {
      case VoiceAssistantStatus.listening:
        unawaited(HapticFeedback.lightImpact());
      case VoiceAssistantStatus.responding:
        unawaited(HapticFeedback.mediumImpact());
      case VoiceAssistantStatus.error:
        unawaited(HapticFeedback.heavyImpact());
      case VoiceAssistantStatus.idle:
      case VoiceAssistantStatus.processing:
        break;
    }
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
          Positioned.fill(
            child: GestureDetector(
              key: const ValueKey('assistant-scrim'),
              behavior: HitTestBehavior.opaque,
              onTap: _dismiss,
              child: const ColoredBox(color: Color(0x66000000)),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                _areaHeight = constraints.maxHeight;
                return Align(
                  key: const ValueKey('assistant-panel'),
                  alignment: Alignment(0, _position),
                  child: ListenableBuilder(
                    key: _panelKey,
                    listenable: _controller,
                    builder: (context, _) => _buildPanel(context),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPanel(BuildContext context) {
    final status = _controller.status;
    final answer = _controller.answer;
    final error = _controller.error;

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (status == VoiceAssistantStatus.error && error != null)
            _ErrorCard(
              error: error,
              onRetry: _controller.startListening,
              onOpenPermissionSettings: widget.onOpenPermissionSettings,
              onOpenApp: widget.onOpenApp,
            )
          else if (answer != null)
            AssistantAnswerCard(
              answer: answer,
              onOpenInApp: () => _openAnswer(answer),
              onOpenSource: widget.onOpenSource,
            ),
          const SizedBox(height: 20),
          _StatusText(controller: _controller),
          const SizedBox(height: 16),
          // Dragging the circle up or down moves the whole panel there.
          GestureDetector(
            key: const ValueKey('assistant-drag'),
            onVerticalDragUpdate: _drag,
            onVerticalDragEnd: (_) => widget.onPositionChanged?.call(_position),
            child: VoiceCircle(
              mode: AssistantScreen.circleModeFor(status),
              level: _controller.level,
              size: widget.settings.circleSize.diameter,
              intensity: widget.settings.animation.intensity,
              onTap: _controller.toggle,
            ),
          ),
          const SizedBox(height: 8),
          IconButton(
            key: const ValueKey('assistant-close'),
            tooltip: context.l10n.dialogClose,
            color: Colors.white70,
            icon: const Icon(Icons.close),
            onPressed: _dismiss,
          ),
        ],
      ),
    );
  }
}

/// What was heard, or what the assistant is doing, above the circle.
class _StatusText extends StatelessWidget {
  const _StatusText({required this.controller});

  final VoiceAssistantController controller;

  String? _hint(AppLocalizations l10n) {
    switch (controller.status) {
      case VoiceAssistantStatus.idle:
        return controller.answer == null ? l10n.assistantHintIdle : null;
      case VoiceAssistantStatus.listening:
        return controller.transcript.isEmpty
            ? l10n.assistantHintListening
            : null;
      case VoiceAssistantStatus.processing:
        switch (controller.processingStep) {
          case ProcessingStep.transcribing:
            return l10n.assistantHintTranscribing;
          case ProcessingStep.summarizing:
            return l10n.assistantHintSummarizing;
          case ProcessingStep.searching:
          case null:
            return l10n.assistantHintSearching;
        }
      case VoiceAssistantStatus.responding:
      case VoiceAssistantStatus.error:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final transcript = controller.transcript;
    final showTranscript = transcript.isNotEmpty && controller.answer == null;
    final hint = _hint(context.l10n);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showTranscript)
          Text(
            transcript,
            key: const ValueKey('assistant-transcript'),
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(color: Colors.white),
          ),
        if (hint != null)
          Padding(
            padding: EdgeInsets.only(top: showTranscript ? 6 : 0),
            child: Text(
              hint,
              key: const ValueKey('assistant-hint'),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.white70,
              ),
            ),
          ),
      ],
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({
    required this.error,
    required this.onRetry,
    this.onOpenPermissionSettings,
    this.onOpenApp,
  });

  final VoiceAssistantError error;
  final VoidCallback onRetry;
  final VoidCallback? onOpenPermissionSettings;
  final VoidCallback? onOpenApp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final (String label, VoidCallback? action) = switch (error.kind) {
      VoiceAssistantErrorKind.permissionDenied => (
        l10n.assistantOpenSettings,
        onOpenPermissionSettings,
      ),
      VoiceAssistantErrorKind.notConfigured => (
        l10n.assistantOpenApp(AppConstants.appName),
        onOpenApp,
      ),
      _ => (l10n.assistantTryAgain, onRetry),
    };

    return Material(
      key: const ValueKey('assistant-error'),
      color: theme.colorScheme.surface,
      elevation: 6,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(18, 16, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.error_outline, color: theme.colorScheme.error),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(error.message, style: theme.textTheme.bodyLarge),
                ),
              ],
            ),
            if (action != null)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  key: const ValueKey('assistant-error-action'),
                  onPressed: action,
                  child: Text(label),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
