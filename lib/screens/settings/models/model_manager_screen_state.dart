import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../widgets/settings/models/model_list.dart';
import 'model_manager_screen.dart';
import 'model_manager_view_model.dart';

class ModelManagerScreenState extends State<ModelManagerScreen> {
  late final ModelManagerViewModel _viewModel =
      widget.viewModel ?? ModelManagerViewModel();

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(_showMessage);
    _viewModel.refresh();
  }

  @override
  void dispose() {
    _viewModel.removeListener(_showMessage);
    if (widget.viewModel == null) _viewModel.dispose();
    super.dispose();
  }

  void _showMessage() {
    final message = _viewModel.takeMessage();
    if (message == null || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.modelsTitle)),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) => _viewModel.isLoaded
            ? ModelList(viewModel: _viewModel)
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
