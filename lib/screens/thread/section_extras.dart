import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/thread_part.dart';
import '../../models/thread_section.dart';
import '../../services/llm/on_device/model_writer.dart';
import '../../services/llm/related_questions_service.dart';
import '../../services/llm/summarizer.dart';
import '../../services/search/search_exceptions.dart';
import '../../services/search/search_provider.dart';
import '../../services/search/search_service.dart';
import 'continued_answer.dart';

class SectionExtras {
  final SearchService searchService;
  final RelatedQuestionsService relatedQuestions;
  final IsCancelled isCancelled;
  final void Function(VoidCallback change) update;

  const SectionExtras({
    required this.searchService,
    required this.relatedQuestions,
    required this.isCancelled,
    required this.update,
  });

  Future<bool> wantsImages() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('enableImageSearch') ?? true;
  }

  Future<void> continueWriting(ThreadSection section) =>
      continueAnswer(section, summarizer: Summarizer(), update: update);

  Future<void> loadRelated(ThreadSection section) =>
      _load(section, ThreadPart.related, () async {
        final questions = await relatedQuestions.generate(
          query: section.query,
          summary: section.summary ?? '',
          found: section.relatedQuestions ?? const [],
          onFound: (questions) => update(() {
            final shown = section.relatedQuestions ?? const [];
            if (questions.length > shown.length) {
              section.relatedQuestions = questions;
            }
          }),
        );
        return () => section.relatedQuestions = questions;
      });

  Future<void> loadImages(ThreadSection section) =>
      _load(section, ThreadPart.images, () async {
        if (!await wantsImages()) return () {};
        final images = await searchService.searchImages(
          section.query,
          isCancelled: isCancelled,
        );
        return () => section.images = images;
      });

  Future<void> _load(
    ThreadSection section,
    ThreadPart part,
    Future<VoidCallback> Function() load,
  ) async {
    update(() {
      section.failed.remove(part);
      section.loading.add(part);
    });
    VoidCallback? show;
    try {
      show = await load();
    } on SearchCancelledException {
      show = () {};
    } on AnswerStoppedException {
      show = () {};
    } catch (e) {
      debugPrint('Could not load $part: $e');
    }
    update(() {
      section.loading.remove(part);
      show == null ? section.failed.add(part) : show();
    });
  }
}
