import 'package:material_ui/material_ui.dart';

import 'summarization_settings_screen_state.dart';
import 'summarization_settings_view_model.dart';

export '../../widgets/settings/summarization/summarization_provider_labels.dart';

class SummarizationSettingsScreen extends StatefulWidget {
  final SummarizationSettingsViewModel? viewModel;
  final WidgetBuilder? modelManagerBuilder;

  const SummarizationSettingsScreen({
    super.key,
    this.viewModel,
    this.modelManagerBuilder,
  });

  @override
  State<SummarizationSettingsScreen> createState() =>
      SummarizationSettingsScreenState();
}
