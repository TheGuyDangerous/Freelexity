import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/ambiguity_detection_model.dart';
import '../../models/disambiguation_option_model.dart';
import '../../models/search_result.dart';
import '../../services/determiner_agent_service.dart';
import '../../services/disambiguation_agent_service.dart';
import '../../services/saved_threads.dart';
import '../../services/search_provider_preference.dart';
import '../../services/search_service.dart';

class ThreadSearchController with ChangeNotifier {
  final SearchService _searchService;
  final DeterminerAgentService _determiner = DeterminerAgentService();
  final DisambiguationAgentService _disambiguation =
      DisambiguationAgentService();

  AmbiguityDetectionResult? ambiguity;
  List<DisambiguationOption> meanings = [];
  SearchStage stage = SearchStage.searching;
  SearchProviderType? provider;
  bool isSlow = false;
  Timer? _slowTimer;
  bool _isClosed = false;

  ThreadSearchController({SearchService? searchService})
    : _searchService = searchService ?? SearchService();

  Map<String, dynamic>? get disambiguationInfo {
    if (ambiguity == null || !ambiguity!.isAmbiguous) return null;
    return {
      'wasDisambiguated': true,
      'ambiguityType': ambiguity!.ambiguityType,
      'originalQuery': ambiguity!.originalQuery,
    };
  }

  Future<void> trackProgress(Duration slowAfter) async {
    _slowTimer = Timer(slowAfter, () => _update(() => isSlow = true));
    final prefs = await SharedPreferences.getInstance();
    _update(() => provider = SearchProviderPreference.read(prefs));
  }

  Future<Map<String, dynamic>?> readSavedThread(String path) async {
    final file = await const SavedThreads().find(path);
    if (file == null) return null;
    return json.decode(await file.readAsString()) as Map<String, dynamic>;
  }

  Future<void> findMeanings(String query) async {
    final results = await _searchService.getBasicSearchResults(query);
    final detected = await _determiner.detectAmbiguity(query);
    if (_isClosed) return;
    ambiguity = detected;
    if (!detected.isAmbiguous) return;

    final options = await _disambiguation.generateOptions(detected, results);
    _update(() => meanings = options);
  }

  Future<Map<String, dynamic>?> search(BuildContext context, String query) {
    _update(() => meanings = []);
    return _searchService.performSearch(
      context,
      query,
      onStage: (newStage) => _update(() => stage = newStage),
    );
  }

  void _update(VoidCallback change) {
    if (_isClosed) return;
    change();
    notifyListeners();
  }

  @override
  void dispose() {
    _isClosed = true;
    _slowTimer?.cancel();
    super.dispose();
  }
}
