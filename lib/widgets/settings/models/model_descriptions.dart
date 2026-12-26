import '../../../l10n/l10n.dart';
import '../../../services/llm/on_device/catalog/curated_model.dart';

extension ModelDescriptions on CuratedModel {
  String localizedDescription(AppLocalizations l10n) => switch (id) {
    'qwen2.5-0.5b-instruct-q4_k_m' => l10n.modelDescriptionQwenSmall,
    'qwen2.5-0.5b-instruct-q8_0' => l10n.modelDescriptionQwenSmallQ8,
    'llama-3.2-1b-instruct-q4_0' => l10n.modelDescriptionLlamaSmallQ4,
    'llama-3.2-1b-instruct-q4_k_m' => l10n.modelDescriptionLlamaSmall,
    'llama-3.2-1b-instruct-q8_0' => l10n.modelDescriptionLlamaSmallQ8,
    'qwen2.5-1.5b-instruct-q4_k_m' => l10n.modelDescriptionQwenMedium,
    'llama-3.2-3b-instruct-q4_k_m' => l10n.modelDescriptionLlamaMedium,
    'phi-3.5-mini-instruct-q4_k_m' => l10n.modelDescriptionPhi,
    _ => description,
  };
}
