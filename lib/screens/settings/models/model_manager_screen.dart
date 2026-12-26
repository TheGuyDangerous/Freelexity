import 'package:material_ui/material_ui.dart';

import 'model_manager_controller.dart';
import 'model_manager_screen_state.dart';

class ModelManagerScreen extends StatefulWidget {
  final ModelManagerController? controller;

  const ModelManagerScreen({super.key, this.controller});

  @override
  State<ModelManagerScreen> createState() => ModelManagerScreenState();
}
