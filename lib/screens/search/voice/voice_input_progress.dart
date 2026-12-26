import '../../../utils/safe_change_notifier.dart';
import 'voice_input_status.dart';

class VoiceInputProgress extends SafeChangeNotifier {
  VoiceInputStatus _status = VoiceInputStatus.idle;
  VoiceInputProblem? _problem;

  VoiceInputStatus get status => _status;
  VoiceInputProblem? get problem => _problem;
  bool get isProcessing => _status == VoiceInputStatus.processing;
  bool get isListening => switch (_status) {
    VoiceInputStatus.starting ||
    VoiceInputStatus.listening ||
    VoiceInputStatus.stopping => true,
    VoiceInputStatus.idle || VoiceInputStatus.processing => false,
  };

  void show(VoiceInputStatus status, {VoiceInputProblem? problem}) {
    _status = status;
    _problem = problem;
    notifyListeners();
  }

  void clearProblem() {
    if (_problem == null) return;
    _problem = null;
    notifyListeners();
  }
}
