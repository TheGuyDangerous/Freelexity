import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../services/llm/llm_settings.dart';

extension SummarizationProviderLabels on SummarizationProviderType {
  String label(AppLocalizations l10n) => switch (this) {
    SummarizationProviderType.claude => l10n.summarizationProviderClaude,
    SummarizationProviderType.groq => l10n.summarizationProviderGroq,
    SummarizationProviderType.localServer =>
      l10n.summarizationProviderLocalServer,
    SummarizationProviderType.onDevice => l10n.summarizationProviderOnDevice,
  };

  String description(AppLocalizations l10n) => switch (this) {
    SummarizationProviderType.claude =>
      l10n.summarizationProviderClaudeDescription,
    SummarizationProviderType.groq => l10n.summarizationProviderGroqDescription,
    SummarizationProviderType.localServer =>
      l10n.summarizationProviderLocalServerDescription,
    SummarizationProviderType.onDevice =>
      l10n.summarizationProviderOnDeviceDescription,
  };

  IconData get icon => switch (this) {
    SummarizationProviderType.claude => Iconsax.magic_star,
    SummarizationProviderType.groq => Iconsax.cloud,
    SummarizationProviderType.localServer => Iconsax.monitor,
    SummarizationProviderType.onDevice => Iconsax.mobile,
  };
}
