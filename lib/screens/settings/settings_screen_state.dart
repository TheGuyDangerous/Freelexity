import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../widgets/settings/settings_list.dart';
import '../../widgets/settings/settings_save_bar.dart';
import 'api_key_check.dart';
import 'settings_controller.dart';
import 'settings_screen.dart';

class SettingsScreenState extends State<SettingsScreen> {
  final SettingsController _controller = SettingsController();
  bool _isValidating = false;

  late final ApiKeyCheck _apiKeyCheck = ApiKeyCheck(
    searchService: widget.searchService,
    groqApiService: widget.groqApiService,
  );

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

  Future<void> _validateAndSave() async {
    final l10n = context.l10n;
    _controller.trimApiKeys();
    setState(() => _isValidating = true);

    String? problem;
    try {
      problem = await _apiKeyCheck.findProblem(_controller, l10n);
      if (!mounted) return;
      if (problem == null) await _controller.save();
    } catch (e) {
      problem = l10n.settingsValidationError('$e');
    }
    if (!mounted) return;

    setState(() => _isValidating = false);
    if (problem == null) {
      _showMessage(l10n.settingsSaved, Colors.green);
    } else {
      _showMessage(problem, Colors.red);
    }
  }

  void _showMessage(String message, Color color) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, style: const TextStyle(color: Colors.white)),
          backgroundColor: color,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => Scaffold(
        appBar: Navigator.of(context).canPop() ? AppBar() : null,
        body: SafeArea(child: SettingsList(controller: _controller)),
        bottomNavigationBar: _controller.hasUnsavedChanges
            ? SettingsSaveBar(
                isValidating: _isValidating,
                onSave: _validateAndSave,
              )
            : null,
      ),
    );
  }
}
