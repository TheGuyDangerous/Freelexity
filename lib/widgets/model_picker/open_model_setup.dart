import 'package:material_ui/material_ui.dart';

import '../../screens/settings/models/model_manager_screen.dart';
import '../../screens/settings/settings_screen.dart';
import '../../screens/settings/summarization/summarization_settings_screen.dart';
import '../../services/llm/llm_changes.dart';
import '../../services/llm/llm_settings.dart';

Future<void> openModelSetup(
  BuildContext context,
  SummarizationProviderType provider,
) async {
  final screen = switch (provider) {
    SummarizationProviderType.onDevice => const ModelManagerScreen(),
    SummarizationProviderType.claude => const SettingsScreen(),
    SummarizationProviderType.localServer =>
      const SummarizationSettingsScreen(),
  };
  await Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => screen));
  llmChanges.value++;
}
