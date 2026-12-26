import 'package:material_ui/material_ui.dart';

import 'summarization_settings_controller.dart';
import 'summarization_settings_screen_state.dart';

class SummarizationSettingsScreen extends StatefulWidget {
  final SummarizationSettingsController? controller;
  final WidgetBuilder? modelManagerBuilder;

  const SummarizationSettingsScreen({
    super.key,
    this.controller,
    this.modelManagerBuilder,
  });

  @override
  State<SummarizationSettingsScreen> createState() =>
      SummarizationSettingsScreenState();
}
