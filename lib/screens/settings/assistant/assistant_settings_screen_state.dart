import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../services/voice_assistant/settings/assistant_setup.dart';
import '../../../services/voice_assistant/speaking/system_voices.dart';
import '../../../widgets/settings/assistant/assistant_settings_list.dart';
import '../../../widgets/settings/common/settings_page.dart';
import 'assistant_settings_controller.dart';
import 'assistant_settings_screen.dart';
import 'eleven_labs_voices_controller.dart';

class AssistantSettingsScreenState extends State<AssistantSettingsScreen> {
  late final AssistantSettingsController _controller =
      AssistantSettingsController(
        store: widget.store,
        setup: widget.setup ?? AssistantSetup(),
        phoneVoices: widget.voices ?? SystemVoices(),
        elevenLabs: ElevenLabsVoicesController(createApi: widget.elevenLabs),
      );
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: _controller.loadDefaultAssistant,
    );
    _controller.load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.loadVoices(Localizations.localeOf(context).languageCode);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openPhoneSettings() async {
    final messenger = ScaffoldMessenger.of(context);
    final message = context.l10n.assistantSettingsOpenFailed;
    if (await _controller.setup.openSystemSettings()) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return SettingsPage(
      title: context.l10n.assistantSettingsTitle,
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => _controller.isLoaded
            ? AssistantSettingsList(
                controller: _controller,
                onOpenPhoneSettings: _openPhoneSettings,
              )
            : const Center(child: CircularProgressIndicator.adaptive()),
      ),
    );
  }
}
