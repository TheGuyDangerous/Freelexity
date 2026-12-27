import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../utils/liquid_glass.dart';
import '../../widgets/settings/settings_list.dart';
import '../../widgets/settings/settings_save_bar.dart';
import 'settings_controller.dart';
import 'settings_screen.dart';

class SettingsScreenState extends State<SettingsScreen> {
  final SettingsController _controller = SettingsController();

  @override
  void initState() {
    super.initState();
    _controller.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await _controller.save();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.settingsSaved,
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.green,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => Scaffold(
        appBar: Navigator.of(context).canPop() ? AppBar() : null,
        extendBody: LiquidGlass.isAvailable,
        body: SafeArea(
          bottom: !LiquidGlass.isAvailable,
          child: SettingsList(controller: _controller),
        ),
        bottomNavigationBar: _controller.hasUnsavedChanges
            ? SettingsSaveBar(onSave: _save)
            : null,
      ),
    );
  }
}
