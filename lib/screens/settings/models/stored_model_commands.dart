import '../../../l10n/l10n.dart';
import '../../../services/llm/on_device/storage/stored_model.dart';
import '../../../services/llm/summarization_provider.dart';
import 'model_manager_controller.dart';

extension StoredModelCommands on ModelManagerController {
  Future<void> select(StoredModel model) async {
    await selectFile(model.fileName);
    showMessage(L10n.current.modelsSelected(model.displayName));
  }

  Future<void> load(StoredModel model) async {
    try {
      await host.load(model.path);
      showMessage(L10n.current.modelsLoaded(model.displayName));
    } on SummarizationException catch (e) {
      showMessage(e.message);
    }
  }

  Future<void> unload() async {
    await host.unload();
    showMessage(L10n.current.modelsUnloaded);
  }

  Future<void> delete(StoredModel model) async {
    if (hostModelFile == model.fileName) await host.unload();
    await store.delete(model.fileName);
    await speedStore.remove(model.fileName);
    if (isSelected(model)) {
      final saved = await settings.load();
      await settings.save(saved.copyWith(clearOnDeviceModel: true));
    }
    await refresh();
    showMessage(L10n.current.modelsDeleted(model.displayName));
  }
}
