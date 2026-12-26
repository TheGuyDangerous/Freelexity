import 'package:material_ui/material_ui.dart';

import 'model_manager_screen_state.dart';
import 'model_manager_view_model.dart';

class ModelManagerScreen extends StatefulWidget {
  final ModelManagerViewModel? viewModel;

  const ModelManagerScreen({super.key, this.viewModel});

  @override
  State<ModelManagerScreen> createState() => ModelManagerScreenState();
}
