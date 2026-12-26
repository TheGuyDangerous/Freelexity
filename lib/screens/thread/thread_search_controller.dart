import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/search_result.dart';
import '../../services/search/search_answer_builder.dart';
import '../../services/search/search_provider_preference.dart';
import '../../services/search/search_service.dart';
import '../../utils/safe_change_notifier.dart';

class ThreadSearchController extends SafeChangeNotifier {
  final SearchService _searchService;

  SearchStage stage = SearchStage.searching;
  SearchProviderType? provider;
  bool isSlow = false;
  Timer? _slowTimer;

  ThreadSearchController({SearchService? searchService})
    : _searchService = searchService ?? SearchService();

  Future<void> trackProgress(Duration slowAfter) async {
    _slowTimer = Timer(slowAfter, () => _update(() => isSlow = true));
    final prefs = await SharedPreferences.getInstance();
    _update(() => provider = SearchProviderPreference.read(prefs));
  }

  Future<Map<String, dynamic>?> search(BuildContext context, String query) {
    return _searchService.performSearch(
      context,
      query,
      onStage: (newStage) => _update(() => stage = newStage),
    );
  }

  void _update(VoidCallback change) {
    change();
    notifyListeners();
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    super.dispose();
  }
}
