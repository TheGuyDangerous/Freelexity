import 'package:material_ui/material_ui.dart';

import '../../app/custom_page_route.dart';
import '../../widgets/thread/loading/thread_loading_app_bar.dart';
import '../../widgets/thread/loading/thread_loading_body.dart';
import 'thread_loading_screen.dart';
import 'thread_screen.dart';
import 'thread_search_controller.dart';

class ThreadLoadingScreenState extends State<ThreadLoadingScreen> {
  late final ThreadSearchController _controller = ThreadSearchController(
    searchService: widget.searchService,
  );

  bool get _isOnTop => mounted && (ModalRoute.of(context)?.isCurrent ?? false);

  @override
  void initState() {
    super.initState();
    if (widget.isSearch) _controller.trackProgress(widget.slowAfter);
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  Future<void> _open() async {
    final savedThread = widget.savedThreadData;
    if (savedThread != null) return _showThread(savedThread);
    if (widget.savedThreadPath != null) {
      try {
        final thread = await _controller.readSavedThread(
          widget.savedThreadPath!,
        );
        if (thread != null) return _showThread(thread);
      } catch (e) {
        debugPrint('Error loading saved thread: $e');
      }
    }
    if (mounted) await _search();
  }

  Future<void> _search() async {
    final results = await _controller.search(context, widget.query);
    if (!mounted || !_isOnTop) return;
    if (results != null) {
      _showThread(results);
    } else {
      Navigator.of(context).pop();
    }
  }

  void _showThread(Map<String, dynamic> thread) {
    if (!_isOnTop) return;
    final results = thread['searchResults'] as List<dynamic>;
    final screen = ThreadScreen(
      query: thread['query'] as String,
      searchResults: List<Map<String, dynamic>>.from(results),
      summary: thread['summary'] as String,
      savedSections: thread['sections'] as List<dynamic>?,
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
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, child) => Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: ThreadLoadingAppBar(isSearch: widget.isSearch),
        body: ThreadLoadingBody(
          controller: _controller,
          isSearch: widget.isSearch,
        ),
      ),
    );
  }
}
