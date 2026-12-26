import '../../../l10n/l10n.dart';
import '../../../services/llm/summarization_provider.dart';
import 'model_manager_controller.dart';

extension ModelImport on ModelManagerController {
  Future<void> importModel() async {
    if (isImporting) return;
    setImporting(true);
    final message = await _importPickedFile();
    await refresh();
    setImporting(false);
    if (message != null) showMessage(message);
  }

  Future<String?> _importPickedFile() async {
    try {
      final picked = await picker.pick();
      if (picked == null) return null;
      final model = await store.import(
        picked.path,
        deleteSource: picked.isTemporaryCopy,
      );
      if (selectedFile == null) await selectFile(model.fileName);
      return L10n.current.modelsImported(model.fileName);
    } on SummarizationException catch (e) {
      return e.message;
    } catch (e) {
      return L10n.current.modelsImportFailed('$e');
    }
  }
}
