import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../services/llm/answer_models.dart';
import '../../services/llm/claude/claude_api.dart';
import '../../services/llm/claude/claude_exception.dart';
import '../../services/llm/claude/claude_key.dart';
import '../../services/llm/claude/claude_key_store.dart';
import '../../services/llm/claude/claude_models.dart';
import '../../services/llm/llm_changes.dart';
import '../../services/llm/llm_settings.dart';
import '../../utils/safe_change_notifier.dart';

class ClaudeKeyController extends SafeChangeNotifier {
  final TextEditingController field = TextEditingController();
  final ClaudeApi _api;
  final ClaudeKeyStore _store = const ClaudeKeyStore();

  bool hasKey = false;
  bool isChecking = false;
  bool isWorking = false;
  String? message;

  ClaudeKeyController({this._api = const ClaudeApi()}) {
    llmChanges.addListener(load);
  }

  Future<void> load() async {
    hasKey = (await _store.read()).isNotEmpty;
    notifyListeners();
  }

  Future<void> check() async {
    if (isChecking) return;
    isChecking = true;
    message = null;
    notifyListeners();
    message = await _findProblem();
    isWorking = message == null;
    message ??= L10n.current.claudeKeyWorks;
    isChecking = false;
    notifyListeners();
  }

  Future<String?> _findProblem() async {
    final typed = field.text.trim();
    final key = hasKey ? await _store.read() : typed;
    if (!canUseClaudeKey(key)) {
      return isClaudeAppToken(key)
          ? L10n.current.claudeKeyAppToken
          : L10n.current.claudeKeyUnknown;
    }
    try {
      final models = await _api.listModels(key);
      await _save(key, models);
    } on ClaudeException catch (e) {
      return e.message;
    } on PlatformException {
      return L10n.current.claudeKeyNotSaved;
    }
    return null;
  }

  Future<void> _save(String key, List<String> models) async {
    await _store.save(key);
    await const ClaudeModels().save(models);
    if (!isDisposed) field.clear();
    if (await AnswerModels().selected() == null) {
      final settings = await LlmSettingsStore().load();
      await LlmSettingsStore().save(
        settings.copyWith(provider: SummarizationProviderType.claude),
      );
    }
    llmChanges.value++;
  }

  void clearMessage() {
    if (message == null) return;
    message = null;
    notifyListeners();
  }

  Future<void> remove() async {
    await _store.remove();
    message = null;
    llmChanges.value++;
  }

  @override
  void dispose() {
    llmChanges.removeListener(load);
    field.dispose();
    super.dispose();
  }
}
