import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/l10n.dart';
import '../../l10n/locale_provider.dart';
import '../../models/voice_assistant_models.dart';
import '../../services/search_history.dart';
import '../../services/voice_assistant/assistant_handoff.dart';
import '../../services/voice_assistant/assistant_platform_bridge.dart';
import '../../services/voice_assistant/assistant_settings.dart';
import '../../services/voice_assistant/device_speech_input.dart';
import '../../services/voice_assistant/elevenlabs_speech_output.dart';
import '../../services/voice_assistant/preferred_speech_input.dart';
import '../../services/voice_assistant/search_answer_engine.dart';
import '../../services/voice_assistant/speech_output.dart';
import '../../services/voice_assistant/tts_speech_output.dart';
import '../../services/voice_assistant/whisper_speech_input.dart';
import '../../theme/theme_provider.dart';
import '../../utils/assistant_launch.dart';
import '../../utils/constants.dart';
import '../thread/thread_screen.dart';
import 'assistant_screen.dart';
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

SpeechOutput speechOutputFor(AssistantSettings settings) {
  final system = TtsSpeechOutput(
    voiceName: settings.voiceName,
    voiceLocale: settings.voiceLocale,
    speechRate: settings.speechRate,
  );
  if (!settings.usesElevenLabs) return system;
  return FallbackSpeechOutput(
    primary: ElevenLabsSpeechOutput(
      api: ElevenLabsApi(apiKey: settings.elevenLabsApiKey),
      voiceId: settings.elevenLabsVoiceId!,
    ),
    fallback: system,
  );
}

Future<void> _saveToHistory(VoiceAnswer answer) async {
  await const SearchHistory().add(query: answer.query, summary: answer.summary);
}

Future<void> _openExternally(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null) return;
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

Widget _threadFor(VoiceAnswer answer) => ThreadScreen(
  query: answer.query,
  searchResults: [for (final source in answer.sources) source.toSearchResult()],
  summary: answer.summary,
);

class AssistantApp extends StatefulWidget {
  const AssistantApp({
    super.key,
    required this.launch,
    required this.controller,
    required this.bridge,
    this.settings = const AssistantSettings(),
    this.handoff = const AssistantHandoff(),
    this.settingsStore = const AssistantSettingsStore(),
    this.openUrl = _openExternally,
    this.threadBuilder = _threadFor,
  });

  final AssistantLaunch launch;
  final VoiceAssistantController controller;
  final AssistantPlatformBridge bridge;

  final AssistantSettings settings;

  final AssistantHandoff handoff;

  final AssistantSettingsStore settingsStore;

  final Future<void> Function(String url) openUrl;

  final Widget Function(VoiceAnswer answer) threadBuilder;

  @override
  State<AssistantApp> createState() => _AssistantAppState();
}

class _AssistantAppState extends State<AssistantApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  VoiceAssistantController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    widget.bridge.setRelaunchHandler(_relaunch);
  }

  @override
  void dispose() {
    widget.bridge.setRelaunchHandler(null);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _relaunch(AssistantLaunch launch) async {
    _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    await _controller.cancel();
    if (_listensOnOpen(launch)) await _controller.startListening();
  }

  Future<void> _openAnswer(VoiceAnswer answer) async {
    await widget.handoff.save(answer);
    if (await widget.bridge.tryOpenApp()) return;
    await widget.handoff.clear();
    await _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (context) => widget.threadBuilder(answer),
      ),
    );
  }

  bool _listensOnOpen(AssistantLaunch launch) =>
      launch.autoListen && widget.settings.listenOnOpen;

  Widget _buildOverlay(BuildContext context) => AssistantScreen(
    controller: _controller,
    autoListen: _listensOnOpen(widget.launch),
    settings: widget.settings,
    onDismiss: widget.bridge.finish,
    onOpenAnswer: (answer) => unawaited(_openAnswer(answer)),
    onOpenSource: (source) => widget.openUrl(source.url),
    onOpenPermissionSettings: widget.bridge.openAppSettings,
    onOpenApp: widget.bridge.openApp,
    onPositionChanged: (position) =>
        unawaited(widget.settingsStore.savePosition(position)),
  );

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, LocaleProvider>(
      builder: (context, themeProvider, localeProvider, _) => MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        navigatorKey: _navigatorKey,
        theme: themeProvider.theme,
        locale: localeProvider.locale,
        localizationsDelegates: L10n.delegates,
        supportedLocales: L10n.supportedLocales,
        builder: L10n.sync,
        onGenerateInitialRoutes: (_) => [
          MaterialPageRoute<void>(
            settings: const RouteSettings(name: Navigator.defaultRouteName),
            builder: _buildOverlay,
          ),
        ],
        onGenerateRoute: (settings) =>
            settings.name == Navigator.defaultRouteName
            ? MaterialPageRoute<void>(
                settings: settings,
                builder: _buildOverlay,
              )
            : null,
      ),
    );
  }
}
