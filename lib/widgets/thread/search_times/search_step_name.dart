import '../../../l10n/l10n.dart';
import '../../../utils/search_times/search_step.dart';

String searchStepName(AppLocalizations l10n, SearchStep step) => switch (step) {
  SearchStep.page => l10n.searchTimesPage,
  SearchStep.results => l10n.searchTimesResults,
  SearchStep.source => l10n.searchTimesSource,
  SearchStep.word => l10n.searchTimesWord,
  SearchStep.answer => l10n.searchTimesAnswer,
  SearchStep.images => l10n.searchTimesImages,
  SearchStep.related => l10n.searchTimesRelated,
};
