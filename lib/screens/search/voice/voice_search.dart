import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../services/voice_input/device_voice_engine.dart';
import '../../../services/voice_input/whisper_service.dart';
import '../../../services/voice_input/whisper_voice_engine.dart';
import '../search_screen.dart';
import 'voice_input_controller.dart';

mixin VoiceSearch on State<SearchScreen> {
  final TextEditingController searchController = TextEditingController();
  late final VoiceInputController voice = VoiceInputController(
    deviceEngine: DeviceVoiceEngine(),
    whisperEngine: WhisperVoiceEngine(),
    onWords: _showWords,
    onFinished: (_) => performSearch(),
  );
  late final AppLifecycleListener _lifecycle;

  void performSearch();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: voice.cancel);
    _loadSettings();
  }

  @override
  void didUpdateWidget(SearchScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isShown == oldWidget.isShown) return;
    if (widget.isShown) {
      _loadSettings();
    } else {
      _cancelAfterFrame();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) == false) _cancelAfterFrame();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    voice.dispose();
    searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      voice.useWhisper = WhisperService.isChosen(prefs);
    });
  }

  Future<void> startVoice() async {
    try {
      await _loadSettings();
    } catch (_) {}
    if (mounted && widget.isShown) await voice.start();
  }

  void toggleListening() {
    if (voice.isListening) {
      voice.stop();
    } else {
      startVoice();
    }
  }

  void _cancelAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) => voice.cancel());
  }

  void _showWords(String words) {
    searchController.value = TextEditingValue(
      text: words,
      selection: TextSelection.collapsed(offset: words.length),
    );
  }
}
