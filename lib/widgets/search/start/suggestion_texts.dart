import '../../../l10n/l10n.dart';
import '../../../models/search_suggestion.dart';

List<SearchSuggestion> firstRowSuggestions(AppLocalizations l10n) => [
  SearchSuggestion(text: l10n.suggestionLoveHormone, emoji: '💝'),
  SearchSuggestion(text: l10n.suggestionAntarctica, emoji: '🌏'),
  SearchSuggestion(text: l10n.suggestionTallestBuilding, emoji: '🏢'),
  SearchSuggestion(text: l10n.suggestionPlanes, emoji: '✈️'),
  SearchSuggestion(text: l10n.suggestionBlueSky, emoji: '🌤'),
  SearchSuggestion(text: l10n.suggestionDeepOcean, emoji: '🦑'),
  SearchSuggestion(text: l10n.suggestionSpaceHistory, emoji: '🚀'),
  SearchSuggestion(text: l10n.suggestionRainbows, emoji: '🌈'),
];

List<SearchSuggestion> secondRowSuggestions(AppLocalizations l10n) => [
  SearchSuggestion(text: l10n.suggestionPagers, emoji: '📟'),
  SearchSuggestion(text: l10n.suggestionIphoneRumors, emoji: '📱'),
  SearchSuggestion(text: l10n.suggestionAncientEgypt, emoji: '🔮'),
  SearchSuggestion(text: l10n.suggestionBees, emoji: '🐝'),
  SearchSuggestion(text: l10n.suggestionVolcanoes, emoji: '🌋'),
  SearchSuggestion(text: l10n.suggestionNorthernLights, emoji: '✨'),
  SearchSuggestion(text: l10n.suggestionVaccines, emoji: '💉'),
  SearchSuggestion(text: l10n.suggestionFastestAnimals, emoji: '🐆'),
];
