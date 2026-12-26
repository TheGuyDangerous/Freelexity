import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../models/voice_answer.dart';
import '../../screens/assistant/answer_thread.dart';
import '../../screens/thread/thread_loading_screen.dart';
import '../../services/voice_assistant/assistant_handoff.dart';
import '../../services/voice_assistant/question_handoff.dart';

class AssistantAnswerReceiver extends StatefulWidget {
  final Widget child;
  final AssistantHandoff handoff;
  final QuestionHandoff questionHandoff;
  final Widget Function(VoiceAnswer answer) threadBuilder;

  const AssistantAnswerReceiver({
    super.key,
    required this.child,
    this.handoff = const AssistantHandoff(),
    this.questionHandoff = const QuestionHandoff(),
    this.threadBuilder = AnswerThread.new,
  });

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

  Future<Widget?> _handedOverScreen() async {
    final question = await widget.questionHandoff.take();
    if (question != null) return ThreadLoadingScreen(query: question);
    final answer = await widget.handoff.take();
    return answer == null ? null : widget.threadBuilder(answer);
  }

  Future<void> _check() async {
    if (_checking) return;
    _checking = true;
    try {
      final screen = await _handedOverScreen();
      if (screen == null || !mounted) return;
      final route = ModalRoute.of(context);
      final navigator = Navigator.of(context);
      if (route != null && !route.isCurrent) {
        navigator.popUntil((other) => other == route);
      }
      unawaited(
        navigator.push(MaterialPageRoute<void>(builder: (context) => screen)),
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
