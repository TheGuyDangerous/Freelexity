import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/words.dart';
import 'llm_settings.dart';
import 'prompt/related_questions_prompt.dart';
import 'provider_for.dart';
import 'summarizer.dart';

class RelatedQuestionsService {
  static const int maxQuestions = 4;

  final LlmSettingsStore _settings;
  final ProviderFactory _createProvider;

  RelatedQuestionsService({
    LlmSettingsStore? settings,
    ProviderFactory? createProvider,
  }) : _settings = settings ?? LlmSettingsStore(),
       _createProvider = createProvider ?? providerFor;

  Future<List<String>> generate({
    required String query,
    required String summary,
    List<String> found = const [],
    ValueChanged<List<String>>? onFound,
  }) async {
    final known = _withNew([], found, query);
    if (known.length == maxQuestions) return known;
    onFound?.call(known);
    try {
      return _withNew(
        known,
        await _askModel(
          query,
          summary,
          maxQuestions - known.length,
          (written) => onFound?.call(_withNew(known, written, query)),
        ),
        query,
      );
    } catch (e) {
      if (known.isEmpty) rethrow;
      debugPrint('Could not get more related questions: $e');
      return known;
    }
  }

  Future<List<String>> _askModel(
    String query,
    String summary,
    int count,
    ValueChanged<List<String>> onWritten,
  ) async {
    final settings = await _settings.load();
    if (settings.requiresGroqKey) {
      final prefs = await SharedPreferences.getInstance();
      if ((prefs.getString('groqApiKey') ?? '').isEmpty) return const [];
    }
    final provider = await _createProvider(settings);
    final prompt = relatedQuestionsPrompt(
      question: query,
      summary: summary,
      count: count,
    );
    final reply = await provider.complete(
      system: prompt.system,
      user: prompt.user,
      maxTokens: 160,
      temperature: 0.4,
      onText: (text) => onWritten(readRelatedQuestions(text)),
    );
    return readRelatedQuestions(reply);
  }

  List<String> _withNew(List<String> known, List<String> found, String query) {
    final seen = [query, ...known].map(_simplified).toSet();
    final fresh = found.where((question) => seen.add(_simplified(question)));
    return [...known, ...fresh].take(maxQuestions).toList();
  }

  String _simplified(String question) => wordsOf(question).join(' ');
}
