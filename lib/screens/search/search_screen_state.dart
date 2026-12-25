import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../l10n/l10n.dart';
import '../../services/voice_input/device_voice_engine.dart';
import '../../services/voice_input/whisper_voice_engine.dart';
import '../../utils/audio_helpers.dart';
import '../../utils/clipboard_helper.dart';
import '../../widgets/keyboard_dismisser.dart';
import '../../widgets/search/search_app_bar.dart';
import '../../widgets/search/search_initial_view.dart';
import '../../widgets/search/search_bar.dart';
import '../../widgets/quick_actions/quick_action_listener.dart';
import '../../widgets/search/voice_problem_message.dart';
import 'search_screen.dart';
import 'voice_input_controller.dart';
import '../../screens/thread/thread_loading_screen.dart';
import '../../utils/constants.dart';

class SearchScreenState extends State<SearchScreen>
    with WidgetsBindingObserver {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  late final Future<void> _settingsReady;
  final FlutterTts _flutterTts = FlutterTts();
  late final VoiceInputController _voice = VoiceInputController(
    deviceEngine: DeviceVoiceEngine(),
    whisperEngine: WhisperVoiceEngine(),
    onWords: _showWords,
    onFinished: (_) => _performSearch(),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _settingsReady = _loadSettings();
    initializeTts(_flutterTts);
  }

  Future<void> _startVoiceFromQuickAction() async {
    // A widget tap can arrive before the settings load.
    try {
      await _settingsReady;
    } catch (_) {}
    if (mounted) await _voice.start();
  }

  void _searchFromQuickAction(String query) {
    _searchController.text = query;
    _performSearch();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _voice.useWhisper = prefs.getBool('useWhisperModel') ?? false;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Another screen on top of this one takes the microphone away.
    if (ModalRoute.isCurrentOf(context) == false) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _voice.cancel());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Not on "inactive": the permission question causes that one too.
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      _voice.cancel();
    }
  }

  void _toggleListening() {
    if (_voice.isListening) {
      _voice.stop();
    } else {
      _voice.start();
    }
  }

  void _showWords(String words) {
    _searchController.value = TextEditingValue(
      text: words,
      selection: TextSelection.collapsed(offset: words.length),
    );
  }

  /// The user types instead: whatever voice input still hears is not wanted.
  void _onTyped(String _) {
    _voice
      ..cancel()
      ..clearProblem();
  }

  void _performSearch() {
    final query = _searchController.text;
    if (query.trim().isEmpty) {
      return;
    }

    _voice.cancel();
    dismissKeyboard();
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            ThreadLoadingScreen(query: query),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  void _shareApp() {
    final l10n = context.l10n;
    copyToClipboard(
      l10n.shareAppText(AppConstants.appName, AppConstants.githubUrl),
      message: l10n.shareLinkCopied,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: SearchAppBar(onSharePressed: _shareApp),
      body: LayoutBuilder(
        builder: (context, constraints) => Column(
          children: [
            const Expanded(child: SearchInitialView()),
            // In landscape the keyboard leaves less room than a few lines of
            // text need. The field then scrolls instead of overflowing.
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                // Runs the home screen widget taps: focus, voice or photo search.
                child: QuickActionListener(
                  onFocusSearch: _searchFocusNode.requestFocus,
                  onStartVoice: _startVoiceFromQuickAction,
                  onQuery: _searchFromQuickAction,
                  child: _buildInput(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInput() {
    return ListenableBuilder(
      listenable: _voice,
      builder: (context, _) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_voice.problem case final problem?)
            VoiceProblemMessage(
              problem: problem,
              onDismissed: _voice.clearProblem,
            ),
          Flexible(
            child: CustomSearchBar(
              controller: _searchController,
              focusNode: _searchFocusNode,
              isListening: _voice.isListening,
              isProcessingVoice: _voice.isProcessing,
              useWhisperModel: _voice.useWhisper,
              onChanged: _onTyped,
              onSubmitted: (_) => _performSearch(),
              onListenPressed: _toggleListening,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _voice.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _flutterTts.stop();
    super.dispose();
  }
}
