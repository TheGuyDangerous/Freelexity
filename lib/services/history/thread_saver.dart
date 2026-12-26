import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/thread_section.dart';
import 'saved_threads.dart';
import 'search_history.dart';

class ThreadSaver {
  final String query;
  final String summary;
  final List<Map<String, dynamic>> searchResults;

  const ThreadSaver({
    required this.query,
    required this.summary,
    required this.searchResults,
  });

  Future<void> addToHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final savedThreads = prefs.getStringList('saved_threads') ?? [];
    if (_isSaved(savedThreads)) return;
    await const SearchHistory().add(query: query, summary: summary);
  }

  Future<bool> save(List<ThreadSection> sections) async {
    final images = sections
        .expand((section) => section.images ?? const <Map<String, String?>>[])
        .take(3)
        .toList();
    final fileName = 'thread_${DateTime.now().millisecondsSinceEpoch}.json';
    try {
      final thread = json.encode({
        'query': query,
        'summary': summary,
        'searchResults': searchResults,
        'images': images,
        'sections': sections,
      });
      final file = await const SavedThreads().fileFor(fileName);
      await file.writeAsString(thread);
      debugPrint('Thread saved to file: ${file.path}');
      await _moveToSaved({
        'query': query,
        'summary': summary,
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
    debugPrint('Updated saved_threads in SharedPreferences: $savedThreads');
    debugPrint('Updated search_history in SharedPreferences: $searchHistory');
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
    return thread['query'] == query;
  }
}
