import 'package:material_ui/material_ui.dart';

import '../../../services/voice_assistant/speaking/eleven_labs_api.dart';
import '../../../services/voice_assistant/speaking/eleven_labs_exception.dart';
import '../../../services/voice_assistant/speaking/eleven_labs_voice.dart';
import '../../../utils/safe_change_notifier.dart';

class ElevenLabsVoicesController extends SafeChangeNotifier {
  final ElevenLabsApi Function(String apiKey) createApi;
  final TextEditingController apiKey = TextEditingController();

  List<ElevenLabsVoice> _voices = const [];
  bool _isLoading = false;
  String? _error;

  ElevenLabsVoicesController({required this.createApi});

  List<ElevenLabsVoice> get voices => _voices;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load() async {
    final key = apiKey.text.trim();
    if (key.isEmpty || _isLoading) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _voices = await createApi(key).voices();
    } on ElevenLabsException catch (e) {
      _error = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    apiKey.dispose();
    super.dispose();
  }
}
