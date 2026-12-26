import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';

import '../../services/image_picker_service.dart';
import '../../services/image_query_service.dart';
import '../../services/quick_actions/quick_action_router.dart';
import 'quick_action_host.dart';

class QuickActionListener extends StatefulWidget {
  const QuickActionListener({
    super.key,
    required this.onFocusSearch,
    required this.onStartVoice,
    required this.onQuery,
    required this.child,
  });

  final VoidCallback onFocusSearch;
  final VoidCallback onStartVoice;
  final ValueChanged<String> onQuery;
  final Widget child;

  @override
  State<QuickActionListener> createState() => _QuickActionListenerState();
}

class _QuickActionListenerState extends State<QuickActionListener> {
  QuickActionScope? _scope;
  bool _searchingPhoto = false;
  bool _checkedLostPhoto = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = QuickActionHost.maybeOf(context);
    final previous = _scope;
    _scope = scope;
    if (scope?.dispatcher == previous?.dispatcher) return;
    previous?.dispatcher.removeListener(_takePending);
    scope?.dispatcher.addListener(_takePending);
    _takePending();
    if (scope != null && !_checkedLostPhoto) {
      _checkedLostPhoto = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _searchWithLostPhoto();
      });
    }
  }

  Future<void> _searchWithLostPhoto() async {
    final imageSearch = _scope?.imageSearch;
    if (imageSearch == null) return;
    await _runPhotoSearch(
      (onPicked) => imageSearch.queryFromLostImage(onPicked: onPicked),
    );
  }

  void _takePending() {
    final action = _scope?.dispatcher.takePending();
    if (action == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _run(action);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _run(QuickAction action) {
    switch (action) {
      case QuickAction.search:
        widget.onFocusSearch();
      case QuickAction.voice:
        widget.onStartVoice();
      case QuickAction.camera:
        _searchWithPhoto(ImagePickSource.camera);
      case QuickAction.gallery:
        _searchWithPhoto(ImagePickSource.gallery);
    }
  }

  Future<void> _searchWithPhoto(ImagePickSource source) async {
    final imageSearch = _scope?.imageSearch;
    if (imageSearch == null) return;
    await _runPhotoSearch(
      (onPicked) => imageSearch.queryFromImage(source, onPicked: onPicked),
    );
  }

  Future<void> _runPhotoSearch(
    Future<String?> Function(void Function() onPicked) search,
  ) async {
    if (_searchingPhoto) return;
    _searchingPhoto = true;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l10n = context.l10n;
    try {
      final query = await search(
        () => messenger?.showSnackBar(
          SnackBar(
            content: Text(l10n.photoSearchReading),
            duration: const Duration(minutes: 1),
          ),
        ),
      );
      messenger?.hideCurrentSnackBar();
      if (query != null && mounted) widget.onQuery(query);
    } on MissingGroqApiKeyException {
      _showMessage(messenger, l10n.photoSearchNeedsKeyOrServer);
    } on ImagePickException catch (error) {
      _showMessage(messenger, error.message);
    } on ImageQueryException catch (error) {
      _showMessage(messenger, error.message);
    } catch (error) {
      debugPrint('Photo search failed: $error');
      _showMessage(messenger, l10n.photoSearchFailed);
    } finally {
      _searchingPhoto = false;
    }
  }

  void _showMessage(ScaffoldMessengerState? messenger, String message) {
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _scope?.dispatcher.removeListener(_takePending);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
