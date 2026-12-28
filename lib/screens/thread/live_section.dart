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
    _showStage(section.stage);
    final prefs = await SharedPreferences.getInstance();
    _isWrittenLive = prefs.getBool('writeAnswerLive') ?? true;
    if (!await extras.wantsImages()) {
      update(() => section.loading.remove(ThreadPart.images));
    }
    if (!context.mounted) return false;
    try {
      final answer = await searchService.performSearch(
        context,
        section.query,
        onStage: _showStage,
        onDraft: _showDraft,
      );
      answer == null ? update(() => section.fail(null)) : _finish(answer);
      return answer != null;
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
    update(() => section.showStage(stage));
    if (stage == SearchStage.summarizing) _startImages();
  }

  void _showDraft(Map<String, dynamic> draft) {
    final text = draft['summary'] as String? ?? '';
    if (text.isEmpty || section.model == null) {
      update(() => section.showDraft(draft));
    }
    if (text.isEmpty) return;
    _startImages();
    if (_isWrittenLive) _pace.add(text);
  }

  void _finish(Map<String, dynamic> answer) {
    _pace.stop();
    update(() {
      section.showDraft(answer);
      section.summary = answer['summary'] as String?;
      section.loading.removeAll({ThreadPart.sources, ThreadPart.answer});
    });
    _startImages();
  }

  void _startImages() {
    final isWanted = section.loading.contains(ThreadPart.images);
    if (_hasAskedForImages || !isWanted) return;
    _hasAskedForImages = true;
    extras.loadImages(section);
  }

  void stop() {
    _slowTimer?.cancel();
    _pace.stop();
  }
}
