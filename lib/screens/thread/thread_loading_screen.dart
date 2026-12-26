import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dart:convert';

import '../../l10n/l10n.dart';
import '../../custom_page_route.dart';
import '../../widgets/thread/loading_shimmer.dart';
import '../../services/saved_threads.dart';
import '../../models/search_result.dart';
import '../../services/search_provider_preference.dart';
import '../../services/search_service.dart';
import 'thread_screen.dart';

class ThreadLoadingScreen extends StatefulWidget {
  final String query;
  final String? savedThreadPath;
  final Map<String, dynamic>? savedThreadData;

  /// Only tests pass one.
  final SearchService? searchService;

  /// How long a search runs before the screen says it is taking a while.
  final Duration slowAfter;

  const ThreadLoadingScreen({
    super.key,
    required this.query,
    this.savedThreadPath,
    this.savedThreadData,
    this.searchService,
    this.slowAfter = const Duration(seconds: 12),
  });

  @override
  State<ThreadLoadingScreen> createState() => _ThreadLoadingScreenState();
}

class _ThreadLoadingScreenState extends State<ThreadLoadingScreen> {
  late final SearchService _searchService =
      widget.searchService ?? SearchService();

  /// What the search is doing, shown above the shimmer.
  SearchStage _stage = SearchStage.searching;
  SearchProviderType? _provider;
  bool _isSlow = false;
  Timer? _slowTimer;

  bool get _isSearching =>
      widget.savedThreadPath == null && widget.savedThreadData == null;

  @override
  void initState() {
    super.initState();
    if (_isSearching) {
      _loadProvider();
      _slowTimer = Timer(widget.slowAfter, () {
        if (mounted) setState(() => _isSlow = true);
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadThreadOrSearch();
    });
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadProvider() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() => _provider = SearchProviderPreference.read(prefs));
    }
  }

  void _onStage(SearchStage stage) {
    if (mounted && stage != _stage) setState(() => _stage = stage);
  }

  Future<void> _loadThreadOrSearch() async {
    if (widget.savedThreadData != null) {
      _navigateToThreadScreen(widget.savedThreadData!);
    } else if (widget.savedThreadPath != null) {
      await _loadSavedThread(widget.savedThreadPath!);
    } else {
      await _performSearch();
    }
  }

  Future<void> _loadSavedThread(String path) async {
    try {
      final file = await const SavedThreads().find(path);
      if (file != null) {
        final jsonString = await file.readAsString();
        final threadData = json.decode(jsonString) as Map<String, dynamic>;
        _navigateToThreadScreen(threadData);
      } else {
        await _performSearch();
      }
    } catch (e) {
      debugPrint('Error loading saved thread: $e');
      await _performSearch();
    }
  }

  Future<void> _performSearch() async {
    if (!mounted) return;
    final results = await _searchService.performSearch(
      context,
      widget.query,
      onStage: _onStage,
    );
    // _isOnTop checks mounted too, but the analyzer only sees this check.
    if (!mounted || !_isOnTop) return;
    if (results != null) {
      _navigateToThreadScreen(results);
    } else {
      Navigator.of(context).pop();
    }
  }

  /// Whether this is still the screen the user sees. It stays mounted while it
  /// animates away, and navigating then would hit the screen below it.
  bool get _isOnTop => mounted && (ModalRoute.of(context)?.isCurrent ?? false);

  void _navigateToThreadScreen(Map<String, dynamic> data) {
    if (!_isOnTop) return;
    Navigator.of(context).pushReplacement(
      fadePageRoute(
        context,
        ThreadScreen(
          query: data['query'] as String,
          searchResults: List<Map<String, dynamic>>.from(
            data['searchResults'] as List<dynamic>,
          ),
          summary: data['summary'] as String,
          savedSections: data['sections'] as List<dynamic>?,
        ),
      ),
    );
  }

  /// The current step, and why a search may take a while.
  Widget _buildProgress(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final provider = _provider;
    final stage = switch (_stage) {
      SearchStage.searching => l10n.threadStageSearching(
        (provider ?? SearchProviderType.brave).shortLabel,
      ),
      SearchStage.reading => l10n.threadStageReading,
      SearchStage.summarizing => l10n.threadStageSummarizing,
    };
    final note = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (provider != null)
            Text(
              stage,
              key: const Key('searchStage'),
              style: theme.textTheme.titleSmall,
            ),
          if (provider == SearchProviderType.google &&
              _stage == SearchStage.searching) ...[
            const SizedBox(height: 4),
            Text(
              l10n.threadGoogleSlowHint,
              key: const Key('googleSlowSearchHint'),
              style: note,
            ),
          ],
          if (_isSlow) ...[
            const SizedBox(height: 4),
            Text(
              l10n.threadTakingLong,
              key: const Key('slowSearchHint'),
              style: note,
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          _isSearching
              ? context.l10n.threadSearching
              : context.l10n.threadLoadingSaved,
          style: theme.textTheme.titleLarge,
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_isSearching) _buildProgress(context),
            LoadingShimmer(isDarkMode: theme.brightness == Brightness.dark),
          ],
        ),
      ),
    );
  }
}
