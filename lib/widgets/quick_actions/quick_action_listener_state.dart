import 'package:material_ui/material_ui.dart';

import '../../services/photo/image_search_service.dart';
import '../../services/photo/picked_image.dart';
import '../../services/quick_actions/quick_action_router.dart';
import 'photo_search_runner.dart';
import 'quick_action_host.dart';
import 'quick_action_listener.dart';
import 'quick_action_scope.dart';

class QuickActionListenerState extends State<QuickActionListener> {
  final _photoSearch = PhotoSearchRunner();
  QuickActionScope? _scope;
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

  void _searchWithPhoto(ImagePickSource source) => _searchPhoto(
    (images, onPicked) => images.queryFromImage(source, onPicked: onPicked),
  );

  void _searchWithLostPhoto() => _searchPhoto(
    (images, onPicked) => images.queryFromLostImage(onPicked: onPicked),
  );

  void _searchPhoto(
    Future<String?> Function(ImageSearchService images, VoidCallback onPicked)
    search,
  ) {
    final images = _scope?.imageSearch;
    if (images == null) return;
    _photoSearch.run(
      context,
      search: (onPicked) => search(images, onPicked),
      onQuery: (query) => widget.onQuery(query),
    );
  }

  @override
  void dispose() {
    _scope?.dispatcher.removeListener(_takePending);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
