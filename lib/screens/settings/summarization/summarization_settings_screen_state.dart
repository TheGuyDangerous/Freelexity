import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../widgets/settings/summarization/summarization_settings_list.dart';
import '../models/model_manager_screen.dart';
import 'local_server_form.dart';
import 'summarization_settings_screen.dart';
import 'summarization_settings_view_model.dart';

class SummarizationSettingsScreenState
    extends State<SummarizationSettingsScreen> {
  late final SummarizationSettingsViewModel _viewModel =
      widget.viewModel ?? SummarizationSettingsViewModel();
  final LocalServerForm _serverForm = LocalServerForm();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _serverForm.dispose();
    if (widget.viewModel == null) _viewModel.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    await _viewModel.load();
    if (!mounted) return;
    _serverForm.fill(_viewModel.settings);
  }

  Future<void> _testConnection() async {
    await _viewModel.testConnection();
    final model = _viewModel.settings.serverModel;
    if (mounted && _serverForm.model.text != model) {
      _serverForm.model.text = model;
    }
  }

  Future<void> _openModelManager() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder:
            widget.modelManagerBuilder ?? (_) => const ModelManagerScreen(),
      ),
    );
    await _viewModel.refreshOnDeviceModel();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.summarizationTitle)),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) => _viewModel.isLoaded
            ? SummarizationSettingsList(
                viewModel: _viewModel,
                serverForm: _serverForm,
                onTestConnection: _testConnection,
                onManageModels: _openModelManager,
              )
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
