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

/// Starts the assistant overlay. Called from `assistantMain` in main.dart,
/// the Dart entry point `AssistantActivity` runs in its own engine, so the
/// overlay does not go through the splash screen or onboarding.
Future<void> runAssistant() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  // AssistantActivity puts the intent details in the initial route.
  final launch =
      AssistantLaunch.fromRoute(binding.platformDispatcher.defaultRouteName);
  // The language picked in the app's settings, read before the first frame.
  final localeProvider = await LocaleProvider.load();
  // The assistant page in Settings: activation, circle, haptics and voice.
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
            // The language picked in the app's settings, if any.
            device: DeviceSpeechInput(
              appLanguage: () => localeProvider.locale?.languageCode,
            ),
            whisper: WhisperSpeechInput(),
          ),
          answerEngine: SearchAnswerEngine(),
          speechOutput: speechOutputFor(settings),
          // The Library lists the assistant's answers with the app's searches
          // (unless incognito mode is on).
          saveAnswer: _saveToHistory,
        ),
      ),
    ),
  );
}

/// How the overlay reads answers out loud: with the ElevenLabs voice picked
/// on the assistant page (and the phone's voice when ElevenLabs fails), or
/// with the phone's voice.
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
      searchResults: [
        for (final source in answer.sources) source.toSearchResult(),
      ],
      summary: answer.summary,
    );

/// The overlay app: [AssistantScreen] on a transparent window, using the
/// app's theme. It owns [controller] and disposes it.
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

  /// The assistant page in Settings.
  final AssistantSettings settings;

  /// Hands "Open in app" answers to the app.
  final AssistantHandoff handoff;

  /// Where the circle's position is remembered.
  final AssistantSettingsStore settingsStore;

  /// Opens a source link (in the browser by default).
  final Future<void> Function(String url) openUrl;

  /// The full answer page "Open in app" shows inside the overlay when the
  /// app itself cannot be opened (the thread screen by default).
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

  /// The assist gesture fired again while the overlay is open: go back to
  /// the circle and start over.
  Future<void> _relaunch(AssistantLaunch launch) async {
    _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    await _controller.cancel();
    if (_listensOnOpen(launch)) await _controller.startListening();
  }

  /// Shows the full thread in the app itself, with its tabs and history,
  /// rather than in the overlay's window; the overlay closes.
  Future<void> _openAnswer(VoiceAnswer answer) async {
    await widget.handoff.save(answer);
    if (await widget.bridge.tryOpenApp()) return;
    // No app to hand over to (not started by AssistantActivity).
    await widget.handoff.clear();
    await _navigatorKey.currentState?.push(MaterialPageRoute<void>(
      builder: (context) => widget.threadBuilder(answer),
    ));
  }

  /// The microphone opens straight away unless the system says the user
  /// prefers typing or the user chose to start with a tap in Settings.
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
        // Position memory: the circle opens where it was left.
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
        // The platform's initial route (/assistant?source=...) only carries
        // launch details, so always start on the overlay alone instead of
        // letting the Navigator look the route up.
        onGenerateInitialRoutes: (_) => [
          MaterialPageRoute<void>(
            settings: const RouteSettings(name: Navigator.defaultRouteName),
            builder: _buildOverlay,
          ),
        ],
        onGenerateRoute: (settings) =>
            settings.name == Navigator.defaultRouteName
                ? MaterialPageRoute<void>(
                    settings: settings, builder: _buildOverlay)
                : null,
      ),
    );
  }
}
