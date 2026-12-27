import '../../../models/thread_part.dart';
import '../../../models/thread_section.dart';
import '../../../services/llm/related_questions_service.dart';
import '../../../utils/search_times/search_step.dart';
import '../../../utils/search_times/search_times.dart';

void markShownSteps(ThreadSection section, SearchTimes times) {
  final questions = section.relatedQuestions?.length ?? 0;
  final isShown = {
    SearchStep.source: section.searchResults?.isNotEmpty ?? false,
    SearchStep.word: section.summary?.isNotEmpty ?? false,
    SearchStep.answer: section.isAnswered,
    SearchStep.images: section.images?.isNotEmpty ?? false,
    SearchStep.related:
        questions == RelatedQuestionsService.maxQuestions ||
        questions > 0 && !section.loading.contains(ThreadPart.related),
  };
  for (final MapEntry(key: step, value: shown) in isShown.entries) {
    if (shown) times.mark(step);
  }
}
