import 'package:material_ui/material_ui.dart';

import '../../app/custom_page_route.dart';
import '../../l10n/l10n.dart';
import '../../widgets/model_picker/ask_for_model.dart';
import '../../widgets/thread/loading/search_paused.dart';
import '../../widgets/thread/loading/thread_loading_app_bar.dart';
import '../../widgets/thread/loading/thread_loading_body.dart';
import 'thread_loading_screen.dart';
import 'thread_screen.dart';
import 'thread_search_controller.dart';

class ThreadLoadingScreenState extends State<ThreadLoadingScreen> {
  late final ThreadSearchController _controller = ThreadSearchController(
    widget.slowAfter,
    searchService: widget.searchService,
  );

  bool get _isOnTop => ModalRoute.of(context)?.isCurrent ?? false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _search());
  }

  Future<void> _search() async {
    final hasModel = await askForModel(context);
    if (!mounted || !_isOnTop) return;
    if (!hasModel) return Navigator.of(context).pop();
    final results = await _controller.search(context, widget.query);
    if (!mounted || !_isOnTop) return;
    if (results != null) {
      _showThread(results);
    } else if (!_controller.isPaused) {
      Navigator.of(context).pop();
    }
  }

  void _showThread(Map<String, dynamic> thread) {
    final results = thread['searchResults'] as List<dynamic>;
    final screen = ThreadScreen(
      query: thread['query'] as String,
      searchResults: List<Map<String, dynamic>>.from(results),
      summary: thread['summary'] as String,
      model: thread['model'] as String?,
    );
    Navigator.of(context).pushReplacement(fadePageRoute(context, screen));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, child) => Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: ThreadLoadingAppBar(
          title: _controller.isPaused ? l10n.threadTitle : l10n.threadSearching,
        ),
        body: _controller.isPaused
            ? SearchPaused(query: widget.query, onRetry: _search)
            : ThreadLoadingBody(controller: _controller),
      ),
    );
  }
}
