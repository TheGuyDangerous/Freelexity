import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../models/voice_assistant_models.dart';
import '../../screens/thread/thread_screen.dart';
import '../../services/voice_assistant/assistant_handoff.dart';

Widget _threadFor(VoiceAnswer answer) => ThreadScreen(
  query: answer.query,
  searchResults: [for (final source in answer.sources) source.toSearchResult()],
  summary: answer.summary,
);

/// Shows the answer the assistant overlay handed over with "Open in app".
///
/// Sits on the home screen. When the app starts or comes back to the
/// foreground with an answer waiting, it closes the screens on top of the
/// home screen and opens the answer's thread.
class AssistantAnswerReceiver extends StatefulWidget {
  const AssistantAnswerReceiver({
    super.key,
    required this.child,
    this.handoff = const AssistantHandoff(),
    this.threadBuilder = _threadFor,
  });

  final Widget child;
  final AssistantHandoff handoff;
  final Widget Function(VoiceAnswer answer) threadBuilder;

  @override
  State<AssistantAnswerReceiver> createState() =>
      _AssistantAnswerReceiverState();
}

class _AssistantAnswerReceiverState extends State<AssistantAnswerReceiver> {
  late final AppLifecycleListener _lifecycle;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    if (_checking) return;
    _checking = true;
    try {
      final answer = await widget.handoff.take();
      if (answer == null || !mounted) return;
      final route = ModalRoute.of(context);
      final navigator = Navigator.of(context);
      if (route != null && !route.isCurrent) {
        navigator.popUntil((other) => other == route);
      }
      unawaited(
        navigator.push(
          MaterialPageRoute<void>(
            builder: (context) => widget.threadBuilder(answer),
          ),
        ),
      );
    } catch (e) {
      debugPrint('Could not show the assistant answer: $e');
    } finally {
      _checking = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
