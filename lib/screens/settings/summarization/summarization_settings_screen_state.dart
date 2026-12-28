import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../widgets/settings/common/settings_page.dart';
import '../../../widgets/settings/summarization/summarization_settings_list.dart';
import '../models/model_manager_screen.dart';
import 'local_server_form.dart';
import 'summarization_settings_controller.dart';
import 'summarization_settings_screen.dart';

class SummarizationSettingsScreenState
    extends State<SummarizationSettingsScreen> {
  late final SummarizationSettingsController _controller =
      widget.controller ?? SummarizationSettingsController();
  final LocalServerForm _serverForm = LocalServerForm();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _serverForm.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    await _controller.load();
    if (!mounted) return;
    _serverForm.fill(_controller.settings);
  }

  Future<void> _testConnection() async {
    await _controller.testConnection();
    final model = _controller.settings.serverModel;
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
    await _controller.refreshOnDeviceModel();
  }

  @override
  Widget build(BuildContext context) {
    return SettingsPage(
      title: context.l10n.summarizationTitle,
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => _controller.isLoaded
            ? SummarizationSettingsList(
                controller: _controller,
                serverForm: _serverForm,
                onTestConnection: _testConnection,
                onManageModels: _openModelManager,
              )
            : const Center(child: CircularProgressIndicator.adaptive()),
      ),
    );
  }
}
