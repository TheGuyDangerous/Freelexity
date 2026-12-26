import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../services/history/saved_thread_reader.dart';
import '../../widgets/library/library_content.dart';
import '../../widgets/library/toolbar/library_toolbar.dart';
import '../thread/thread_loading_screen.dart';
import '../thread/thread_screen.dart';
import 'library_controller.dart';
import 'library_screen.dart';

class LibraryScreenState extends State<LibraryScreen> {
  final LibraryController _controller = LibraryController();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _controller.reload);
    _controller.load();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openItem(Map<String, dynamic> item) async {
    final path = item['path'] as String?;
    if (path == null) {
      _search(item['query'] as String);
      return;
    }

    final thread = await SavedThreadReader().read(path);
    if (!mounted) return;
    if (thread == null) {
      _offerNewSearch(item['query'] as String);
      return;
    }
    _open(
      ThreadScreen(
        query: thread.query,
        searchResults: thread.searchResults,
        summary: thread.summary,
        savedSections: thread.sections,
      ),
    );
  }

  void _offerNewSearch(String query) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(context.l10n.librarySavedThreadFailed),
          action: SnackBarAction(
            label: context.l10n.librarySearchAgain,
            onPressed: () {
              if (mounted) _search(query);
            },
          ),
        ),
      );
  }

  void _search(String query) => _open(ThreadLoadingScreen(query: query));

  void _open(Widget screen) {
    unawaited(
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            LibraryToolbar(controller: _controller),
            Expanded(
              child: LibraryContent(
                controller: _controller,
                onItemTap: _openItem,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
