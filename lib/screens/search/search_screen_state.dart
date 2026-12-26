import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/l10n.dart';
import '../../custom_page_route.dart';
import '../../services/voice_input/device_voice_engine.dart';
import '../../services/voice_input/whisper_voice_engine.dart';
import '../../utils/audio_helpers.dart';
import '../../utils/share_helper.dart';
import '../../widgets/keyboard_dismisser.dart';
import '../../widgets/search/search_app_bar.dart';
import '../../widgets/search/search_initial_view.dart';
import '../../widgets/search/search_bar.dart';
import '../../services/image_picker_service.dart';
import '../../services/quick_actions/quick_action_router.dart';
import '../../widgets/quick_actions/quick_action_host.dart';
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
    _loadSettings();
    initializeTts(_flutterTts);
  }

  Future<void> _startVoice() async {
    try {
      await _loadSettings();
    } catch (_) {}
    if (mounted && widget.isShown) await _voice.start();
  }

  void _searchWithPhoto(ImagePickSource source) {
    _voice.cancel();
    dismissKeyboard();
    QuickActionHost.maybeOf(context)?.dispatcher.dispatch(switch (source) {
      ImagePickSource.camera => QuickAction.camera,
      ImagePickSource.gallery => QuickAction.gallery,
    });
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
  void didUpdateWidget(SearchScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isShown == oldWidget.isShown) return;
    if (widget.isShown) {
      _loadSettings();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _voice.cancel());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) == false) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _voice.cancel());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      _voice.cancel();
    }
  }

  void _toggleListening() {
    if (_voice.isListening) {
      _voice.stop();
    } else {
      _startVoice();
    }
  }

  void _showWords(String words) {
    _searchController.value = TextEditingValue(
      text: words,
      selection: TextSelection.collapsed(offset: words.length),
    );
  }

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
    Navigator.of(context)
        .push(fadePageRoute(context, ThreadLoadingScreen(query: query)));
  }

  void _shareApp(Rect button) {
    final l10n = context.l10n;
    shareText(
      l10n.shareAppText(AppConstants.appName, AppConstants.githubUrl),
      origin: button,
      copiedMessage: l10n.shareLinkCopied,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: SearchAppBar(onSharePressed: _shareApp),
      body: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            children: [
              const Expanded(child: SearchInitialView()),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: 16,
                    end: 16,
                    bottom: 16,
                  ),
                  child: QuickActionListener(
                    onFocusSearch: _searchFocusNode.requestFocus,
                    onStartVoice: _startVoice,
                    onQuery: _searchFromQuickAction,
                    child: _buildInput(),
                  ),
                ),
              ),
            ],
          ),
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
              onPhotoSearch: QuickActionHost.maybeOf(context) == null
                  ? null
                  : _searchWithPhoto,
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
