import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../models/thread_section.dart';
import '../../services/history/thread_saver.dart';
import '../../widgets/thread/questions/follow_up_bar.dart';
import '../../widgets/thread/thread_app_bar.dart';
import '../../widgets/thread/thread_section_list.dart';
import 'answer_reader.dart';
import 'thread_controller.dart';
import 'thread_screen.dart';

class ThreadScreenState extends State<ThreadScreen>
    with SingleTickerProviderStateMixin {
  final AnswerReader _reader = AnswerReader();
  late final ThreadController _controller = ThreadController(
    searchService: widget.searchService,
    relatedQuestions: widget.relatedQuestionsService,
    slowAfter: widget.slowAfter,
    onFirstAnswer: () => _saver.addToHistory(),
  );
  late final ThreadSaver _saver = ThreadSaver(_controller.sections);
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    value: 1,
  );

  @override
  void initState() {
    super.initState();
    if (widget.savedSections != null) {
      _controller.showSaved(widget.savedSections!);
    } else if (widget.summary != null) {
      _controller.showAnswer(
        ThreadSection(
          query: widget.query,
          summary: widget.summary,
          searchResults: widget.searchResults,
        ),
      );
    } else {
      _controller.sections.add(ThreadSection(query: widget.query)..start());
      WidgetsBinding.instance.addPostFrameCallback((_) => _search());
      return;
    }
    _saver.addToHistory();
  }

  void _search() => _controller.search(context, _controller.sections.first);

  Future<void> _saveThread() async {
    final isSaved = await _saver.save();
    if (!mounted) return;
    final l10n = context.l10n;
    final message = Text(isSaved ? l10n.threadSaved : l10n.threadSaveFailed);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: message));
  }

  Future<void> _close() async {
    await _fade.reverse();
    if (!mounted) return;
    if (ModalRoute.of(context)?.isCurrent ?? false) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _controller.dispose();
    _reader.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) _reader.stop();
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: SafeArea(
          child: Column(
            children: [
              ThreadAppBar(
                controller: _controller,
                onClose: _close,
                onSave: _saveThread,
              ),
              Expanded(
                child: FadeTransition(
                  opacity: _fade,
                  child: ThreadSectionList(
                    controller: _controller,
                    reader: _reader,
                  ),
                ),
              ),
              FollowUpBar(controller: _controller),
            ],
          ),
        ),
      ),
    );
  }
}
