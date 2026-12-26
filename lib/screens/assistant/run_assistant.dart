import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/locale_provider.dart';
import '../../models/voice_answer.dart';
import '../../services/search_history.dart';
import '../../services/voice_assistant/assistant_platform_bridge.dart';
import '../../services/voice_assistant/assistant_settings_store.dart';
import '../../services/voice_assistant/device_speech_input.dart';
import '../../services/voice_assistant/preferred_speech_input.dart';
import '../../services/voice_assistant/search_answer_engine.dart';
import '../../services/voice_assistant/whisper_speech_input.dart';
import '../../theme/theme_provider.dart';
import '../../utils/assistant_launch.dart';
import 'assistant_app.dart';
import 'assistant_speech_output.dart';
import 'voice_assistant_controller.dart';

Future<void> runAssistant() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  final launch = AssistantLaunch.fromRoute(
    binding.platformDispatcher.defaultRouteName,
  );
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
