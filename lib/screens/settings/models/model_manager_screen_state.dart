import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../widgets/settings/common/settings_page.dart';
import '../../../widgets/settings/models/model_list.dart';
import 'model_manager_controller.dart';
import 'model_manager_screen.dart';

class ModelManagerScreenState extends State<ModelManagerScreen> {
  late final ModelManagerController _controller =
      widget.controller ?? ModelManagerController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_showMessage);
    _controller.refresh();
  }

  @override
  void dispose() {
    _controller.removeListener(_showMessage);
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _showMessage() {
    final message = _controller.takeMessage();
    if (message == null || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return SettingsPage(
      title: context.l10n.modelsTitle,
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => _controller.isLoaded
            ? ModelList(controller: _controller)
            : const Center(child: CircularProgressIndicator.adaptive()),
      ),
    );
  }
}
