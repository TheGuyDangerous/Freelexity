import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:iconsax/iconsax.dart';

import 'dart:convert';

import '../../widgets/library/history_list.dart';
import '../../widgets/library/empty_state.dart';
import '../../widgets/library/incognito_message.dart';

import 'package:pull_to_refresh/pull_to_refresh.dart';

import 'library_screen.dart';
import '../thread/thread_screen.dart';
import '../thread/thread_loading_screen.dart';
import '../../services/llm/summary_cache.dart';
import '../../l10n/l10n.dart';
import '../../utils/number_formatter.dart';
import '../../services/saved_threads.dart';

const int maxHistoryItems = 50;

class LibraryScreenState extends State<LibraryScreen> {
  List<Map<String, dynamic>> _searchHistory = [];
  List<Map<String, dynamic>> _filteredHistory = [];
  bool _isIncognitoMode = false;
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();
  final RefreshController _refreshController = RefreshController(
    initialRefresh: false,
  );

  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _reloadOnResume);
    _loadSearchHistory();
  }

  Future<void> _reloadOnResume() async {
    await _loadSearchHistory();
    if (mounted && _searchController.text.isNotEmpty) {
      _filterSearchResults(_searchController.text);
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _searchController.dispose();
    _refreshController.dispose();
    super.dispose();
  }

  Future<void> _loadSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    // Answers of the voice assistant are written by its own Flutter engine.
    await prefs.reload();
    if (!mounted) return;
    _isIncognitoMode = prefs.getBool('incognitoMode') ?? false;
    if (!_isIncognitoMode) {
      final savedThreads = prefs.getStringList('saved_threads') ?? [];
      final searchHistory = prefs.getStringList('search_history') ?? [];
      debugPrint('Loaded saved_threads from SharedPreferences: $savedThreads');
      debugPrint(
        'Loaded search_history from SharedPreferences: $searchHistory',
      );

      setState(() {
        _searchHistory = [
          ...savedThreads.map((item) {
            try {
              final data = json.decode(item) as Map<String, dynamic>;
              data['isSaved'] = true;
              debugPrint('Loaded saved thread: $data');
              return data;
            } catch (e) {
              debugPrint('Error decoding saved thread: $e');
              return null;
            }
          }).whereType<Map<String, dynamic>>(),
          ...searchHistory.map((item) {
            try {
              final data = json.decode(item) as Map<String, dynamic>;
              data['isSaved'] = false;
              debugPrint('Loaded search history item: $data');
              return data;
            } catch (e) {
              debugPrint('Error decoding search history item: $e');
              return null;
            }
          }).whereType<Map<String, dynamic>>(),
        ];

        // Remove duplicates based on query and timestamp
        _searchHistory = _searchHistory.fold<List<Map<String, dynamic>>>([], (
          list,
          item,
        ) {
          if (!list.any(
            (element) =>
                element['query'] == item['query'] &&
                element['timestamp'] == item['timestamp'],
          )) {
            list.add(item);
          }
          return list;
        });

        // Sort the combined list by timestamp
        _searchHistory.sort(
          (a, b) =>
              DateTime.parse(b['timestamp'] as String)
                  .compareTo(DateTime.parse(a['timestamp'] as String)),
        );

        _filteredHistory = List.from(_searchHistory);
      });
    } else {
      setState(() {
        _searchHistory = [];
        _filteredHistory = [];
      });
    }
  }

  void _filterSearchResults(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredHistory = List.from(_searchHistory);
      });
      return;
    }

    setState(() {
      _filteredHistory = _searchHistory
          .where(
            (item) => item['query'].toString().toLowerCase().contains(
              query.toLowerCase(),
            ),
          )
          .toList();
    });
  }

  Future<void> _onDeleteItem(int index) async {
    final item = _filteredHistory[index];
    final originalIndex = _searchHistory.indexWhere(
      (original) =>
          original['query'] == item['query'] &&
          original['timestamp'] == item['timestamp'],
    );

    if (originalIndex != -1) {
      setState(() {
        _searchHistory.removeAt(originalIndex);
        _filteredHistory.removeAt(index);
      });
      await _saveSearchHistory();
    }
  }

  Future<void> _onClearAll() async {
    setState(() {
      _searchHistory.clear();
      _filteredHistory.clear();
    });
    await _saveSearchHistory();
    // Cached summaries would otherwise keep past searches for a week.
    await SummaryCache().clear();
  }

  Future<void> _saveSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    if (_searchHistory.length > maxHistoryItems) {
      _searchHistory = _searchHistory.sublist(0, maxHistoryItems);
    }
    final savedThreads = _searchHistory
        .where((item) => item['isSaved'] == true)
        .toList();
    final searchHistory = _searchHistory
        .where((item) => item['isSaved'] != true)
        .toList();

    await prefs.setStringList(
      'saved_threads',
      savedThreads.map((item) => json.encode(item)).toList(),
    );
    await prefs.setStringList(
      'search_history',
      searchHistory.map((item) => json.encode(item)).toList(),
    );
  }

  Future<void> _onRefresh() async {
    await _loadSearchHistory();
    _refreshController.refreshCompleted();
  }

  void _showFilterOptions() {
    // Placeholder for filter functionality
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.libraryFilterSoon)));
  }

  void _showExportImportOptions() {
    // Placeholder for export/import functionality
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.libraryExportSoon)));
  }

  void _showStats() {
    // Placeholder for stats functionality
    final l10n = context.l10n;
    final totalSaved = _searchHistory
        .where((item) => item['isSaved'] == true)
        .length;
    final totalHistory = _searchHistory.length - totalSaved;

    showModalBottomSheet<void>(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.libraryStatsTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            _buildStatRow(
              l10n.libraryStatsTotal,
              formatNumber(_searchHistory.length, l10n),
            ),
            _buildStatRow(
              l10n.libraryStatsSaved,
              formatNumber(totalSaved, l10n),
            ),
            _buildStatRow(
              l10n.libraryStatsHistory,
              formatNumber(totalHistory, l10n),
            ),
          ],
        ),
      ),
    );
  }

  /// Centers [message], and lets it scroll where it does not fit, as on an
  /// iPhone in landscape.
  Widget _fillOrScroll(Widget message) => CustomScrollView(
    slivers: [SliverFillRemaining(hasScrollBody: false, child: message)],
  );

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (!_showSearch) ...[
                    // Shrinks a long translation of the title so the
                    // buttons still fit on a narrow phone.
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          context.l10n.libraryTitle,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Iconsax.chart),
                      onPressed: _showStats,
                    ),
                    IconButton(
                      icon: const Icon(Iconsax.search_normal),
                      onPressed: () => setState(() => _showSearch = true),
                    ),
                    IconButton(
                      icon: const Icon(Iconsax.export_1),
                      onPressed: _showExportImportOptions,
                    ),
                  ] else ...[
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        decoration: InputDecoration(
                          hintText: context.l10n.librarySearchHint,
                          border: InputBorder.none,
                          prefixIcon: const Icon(Iconsax.search_normal),
                          suffixIcon: IconButton(
                            icon: const Icon(Iconsax.close_circle),
                            onPressed: () {
                              _searchController.clear();
                              _filterSearchResults('');
                              setState(() => _showSearch = false);
                            },
                          ),
                        ),
                        onChanged: _filterSearchResults,
                      ),
                    ),
                  ],
                  IconButton(
                    icon: const Icon(Iconsax.filter),
                    onPressed: _showFilterOptions,
                  ),
                ],
              ),
            ),
            Expanded(
              child: SmartRefresher(
                controller: _refreshController,
                header: defaultTargetPlatform == TargetPlatform.iOS
                    ? null
                    : MaterialClassicHeader(
                        color: theme.primaryColor,
                        semanticsLabel: MaterialLocalizations.of(context)
                            .refreshIndicatorSemanticLabel,
                      ),
                onRefresh: _onRefresh,
                child: _isIncognitoMode
                    ? _fillOrScroll(const IncognitoMessage())
                    : _filteredHistory.isEmpty
                    ? _fillOrScroll(const EmptyState())
                    : HistoryList(
                        searchHistory: _filteredHistory,
                        onDeleteItem: _onDeleteItem,
                        onClearAll: _onClearAll,
                        onItemTap: _handleItemTap,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleItemTap(Map<String, dynamic> item) async {
    final savedThreadPath = item['path'] as String?;
    if (savedThreadPath == null) {
      debugPrint('No saved thread path found');
      _performNewSearch(item['query'] as String);
      return;
    }

    final Widget thread;
    try {
      final file = await const SavedThreads().find(savedThreadPath);
      if (file == null) {
        debugPrint('Saved thread file does not exist: $savedThreadPath');
        _offerNewSearch(item['query'] as String);
        return;
      }
      final threadData = json.decode(await file.readAsString());
      thread = _savedThread(threadData as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Error loading saved thread: $e');
      _offerNewSearch(item['query'] as String);
      return;
    }
    if (!mounted) return;
    unawaited(
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => thread)),
    );
  }

  /// A new search gives another answer and needs the network, so the user
  /// decides about it.
  void _offerNewSearch(String query) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(context.l10n.librarySavedThreadFailed),
          action: SnackBarAction(
            label: context.l10n.librarySearchAgain,
            onPressed: () {
              if (mounted) _performNewSearch(query);
            },
          ),
        ),
      );
  }

  /// The thread saved in a file, from the file's decoded JSON.
  static ThreadScreen _savedThread(Map<String, dynamic> threadData) {
    final sections = threadData['sections'] as List<dynamic>?;
    return ThreadScreen(
      query: threadData['query'] as String,
      searchResults: List<Map<String, dynamic>>.from(
        threadData['searchResults'] as List<dynamic>,
      ),
      summary: threadData['summary'] as String,
      savedSections: sections != null
          ? List<Map<String, dynamic>>.from(sections)
          : null,
    );
  }

  void _performNewSearch(String query) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ThreadLoadingScreen(query: query),
      ),
    );
  }
}
