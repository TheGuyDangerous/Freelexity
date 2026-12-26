import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/search_stage.dart';
import '../../models/thread_part.dart';
import '../../models/thread_section.dart';
import '../../services/search/search_error.dart';
import '../../services/search/search_service.dart';
import 'answer_pace.dart';
import 'section_extras.dart';

class LiveSection {
  final ThreadSection section;
  final SearchService searchService;
  final SectionExtras extras;
  final Duration slowAfter;
  final void Function(VoidCallback change) update;

  late final AnswerPace _pace = AnswerPace(
    (text) => update(() => section.summary = text),
  );
  Timer? _slowTimer;
  bool _isWrittenLive = true;
  bool _hasAskedForImages = false;

  LiveSection({
    required this.section,
    required this.searchService,
    required this.extras,
    required this.slowAfter,
    required this.update,
  });

  Future<bool> search(BuildContext context) async {
    update(section.start);
    _showStage(SearchStage.searching);
    final prefs = await SharedPreferences.getInstance();
    _isWrittenLive = prefs.getBool('writeAnswerLive') ?? true;
    if (!await extras.wantsImages()) {
      update(() => section.loading.remove(ThreadPart.images));
      _hasAskedForImages = true;
    }
    if (!context.mounted) return false;
    try {
      final answer = await searchService.performSearch(
        context,
        section.query,
        onStage: _showStage,
        onDraft: _showDraft,
      );
      if (answer == null) return false;
      _finish(answer);
      return true;
    } catch (e) {
      update(() => section.fail(searchErrorMessage(e)));
      return false;
    } finally {
      stop();
    }
  }

  void _showStage(SearchStage stage) {
    _slowTimer?.cancel();
    _slowTimer = Timer(slowAfter, () => update(() => section.isSlow = true));
    update(() {
      section.stage = stage;
      section.isSlow = false;
      if (stage != SearchStage.searching) {
        section.loading.remove(ThreadPart.sources);
      }
    });
  }

  void _showDraft(Map<String, dynamic> draft) {
    update(() => _show(draft));
    final text = draft['summary'] as String? ?? '';
    if (text.isEmpty) return;
    _startImages();
    if (_isWrittenLive) _pace.add(text);
  }

  void _finish(Map<String, dynamic> answer) {
    _pace.stop();
    update(() {
      _show(answer);
      section.summary = answer['summary'] as String?;
      section.loading.removeAll({ThreadPart.sources, ThreadPart.answer});
    });
    _startImages();
  }

  void _show(Map<String, dynamic> answer) {
    section.showSources(answer['searchResults'] as List<Map<String, dynamic>>);
    section.model = answer['model'] as String? ?? section.model;
    final questions = answer['relatedQuestions'] as List<String>? ?? const [];
    if (questions.isNotEmpty) section.relatedQuestions = questions;
  }

  void _startImages() {
    if (_hasAskedForImages) return;
    _hasAskedForImages = true;
    extras.loadImages(section);
  }

  void stop() {
    _slowTimer?.cancel();
    _pace.stop();
  }
}
