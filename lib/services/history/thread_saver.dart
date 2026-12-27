import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/thread_section.dart';
import 'saved_threads.dart';
import 'search_history.dart';

class ThreadSaver {
  final List<ThreadSection> sections;

  const ThreadSaver(this.sections);

  String get _query => sections.first.query;
  String? get _summary => sections.first.summary;

  Future<void> addToHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final savedThreads = prefs.getStringList('saved_threads') ?? [];
    if (_isSaved(savedThreads)) return;
    await const SearchHistory().add(query: _query, summary: _summary);
  }

  Future<bool> save() async {
    final images = sections
        .expand((section) => section.images ?? const <Map<String, String?>>[])
        .take(3)
        .toList();
    final fileName = 'thread_${DateTime.now().millisecondsSinceEpoch}.json';
    try {
      final thread = json.encode({
        'query': _query,
        'summary': _summary,
        'searchResults': sections.first.searchResults ?? [],
        'images': images,
        'sections': sections,
      });
      final file = await const SavedThreads().fileFor(fileName);
      await file.writeAsString(thread);
      debugPrint('Thread saved to file: ${file.path}');
      await _moveToSaved({
        'query': _query,
        'summary': _summary,
        'path': fileName,
        'timestamp': DateTime.now().toIso8601String(),
        'isSaved': true,
        'images': images,
      });
      return true;
    } catch (e) {
      debugPrint('Error saving thread: $e');
      return false;
    }
  }

  Future<void> _moveToSaved(Map<String, dynamic> thread) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final savedThreads = prefs.getStringList('saved_threads') ?? [];
    final searchHistory = prefs.getStringList('search_history') ?? [];

    savedThreads.removeWhere(_isSameQuestion);
    searchHistory.removeWhere(_isSameQuestion);
    savedThreads.insert(0, json.encode(thread));

    await prefs.setStringList('saved_threads', savedThreads);
    await prefs.setStringList('search_history', searchHistory);
  }

  bool _isSaved(List<String> savedThreads) {
    return savedThreads.any((entry) {
      try {
        return _isSameQuestion(entry);
      } catch (e) {
        return false;
      }
    });
  }

  bool _isSameQuestion(String entry) {
    final thread = json.decode(entry) as Map<String, dynamic>;
    return thread['query'] == _query;
  }
}
