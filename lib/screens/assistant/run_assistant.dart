import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/locale_provider.dart';
import '../../models/voice_answer.dart';
import '../../services/history/search_history.dart';
import '../../services/search/remove_brave_settings.dart';
import '../../services/voice_assistant/assistant_launch.dart';
import '../../services/voice_assistant/assistant_platform_bridge.dart';
import '../../services/voice_assistant/listening/device_speech_input.dart';
import '../../services/voice_assistant/listening/preferred_speech_input.dart';
import '../../services/voice_assistant/listening/whisper_speech_input.dart';
import '../../services/voice_assistant/search_answer_engine.dart';
import '../../services/voice_assistant/settings/assistant_settings_store.dart';
import '../../theme/theme_provider.dart';
import 'assistant_app.dart';
import 'controller/assistant_speech_output.dart';
import 'controller/voice_assistant_controller.dart';

Future<void> runAssistant() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  final launch = AssistantLaunch.fromRoute(
    binding.platformDispatcher.defaultRouteName,
  );
  await removeBraveSettings();
  final localeProvider = await LocaleProvider.load();
  final settings = await const AssistantSettingsStore().load();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
        ChangeNotifierProvider.value(value: localeProvider),
      ],
      child: AssistantApp(
        launch: launch,
        settings: settings,
        bridge: AssistantPlatformBridge(),
        controller: VoiceAssistantController(
          speechInput: PreferredSpeechInput(
            device: DeviceSpeechInput(
              appLanguage: () => localeProvider.locale?.languageCode,
            ),
            whisper: WhisperSpeechInput(),
          ),
          answerEngine: SearchAnswerEngine(),
          speechOutput: speechOutputFor(settings),
          saveAnswer: _saveToHistory,
        ),
      ),
    ),
  );
}

Future<void> _saveToHistory(VoiceAnswer answer) async {
  await const SearchHistory().add(query: answer.query, summary: answer.summary);
}
