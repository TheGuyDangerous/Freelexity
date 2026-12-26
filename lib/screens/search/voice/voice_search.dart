import 'package:material_ui/material_ui.dart';

import '../../../services/voice_input/device_voice_engine.dart';
import '../search_screen.dart';
import 'voice_input_controller.dart';

mixin VoiceSearch on State<SearchScreen> {
  final TextEditingController searchController = TextEditingController();
  late final VoiceInputController voice = VoiceInputController(
    engine: DeviceVoiceEngine(),
    onWords: _showWords,
    onFinished: (_) => performSearch(),
  );
  late final AppLifecycleListener _lifecycle;

  void performSearch();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: voice.cancel);
  }

  @override
  void didUpdateWidget(SearchScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isShown && !widget.isShown) _cancelAfterFrame();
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

  Future<void> startVoice() async {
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
