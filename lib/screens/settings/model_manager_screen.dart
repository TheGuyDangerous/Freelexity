import 'package:material_ui/material_ui.dart';
import 'package:iconsax/iconsax.dart';

import '../../l10n/l10n.dart';
import '../../services/llm/on_device/model_catalog.dart';
import '../../services/llm/on_device/model_store.dart';
import '../../services/llm/on_device/on_device_model_host.dart';
import '../../utils/byte_format.dart';
import '../../utils/number_formatter.dart';
import 'model_manager_view_model.dart';

/// Downloads, imports, selects, loads and deletes on-device GGUF models,
/// and shows the storage and RAM they need.
class ModelManagerScreen extends StatefulWidget {
  const ModelManagerScreen({super.key, this.viewModel});

  /// Injected in tests; the screen creates (and disposes) its own otherwise.
  final ModelManagerViewModel? viewModel;

  @override
  State<ModelManagerScreen> createState() => _ModelManagerScreenState();
}

class _ModelManagerScreenState extends State<ModelManagerScreen> {
  late final ModelManagerViewModel _viewModel =
      widget.viewModel ?? ModelManagerViewModel();

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(_showMessage);
    _viewModel.refresh();
  }

  @override
  void dispose() {
    _viewModel.removeListener(_showMessage);
    if (widget.viewModel == null) _viewModel.dispose();
    super.dispose();
  }

  void _showMessage() {
    final message = _viewModel.takeMessage();
    if (message == null || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirmDelete(StoredModel model) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.modelsDeleteTitle(model.displayName)),
        content: Text(
          l10n.modelsDeleteBody(formatBytes(model.sizeBytes, l10n)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.dialogCancel),
          ),
          TextButton(
            key: const Key('confirm-delete'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.dialogDelete),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await _viewModel.delete(model);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(title: Text(l10n.modelsTitle)),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          if (!_viewModel.isLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          final imported = _viewModel.importedModels;
          return ListView(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 16) +
                MediaQuery.paddingOf(context),
            children: [
              _StatusCard(viewModel: _viewModel),
              const SizedBox(height: 12),
              Text(
                l10n.modelsKeepOpen,
                style: _muted(theme, theme.textTheme.bodySmall),
              ),
              _heading(theme, l10n.modelsDownloadHeading),
              for (final model in curatedModels) ...[
                _CuratedModelCard(
                  model: model,
                  viewModel: _viewModel,
                  onDelete: _confirmDelete,
                ),
                const SizedBox(height: 12),
              ],
              _heading(theme, l10n.modelsOwnHeading),
              if (imported.isEmpty)
                Text(
                  l10n.modelsImportHint,
                  style: _muted(theme, theme.textTheme.bodyMedium),
                ),
              for (final model in imported) ...[
                _Card(
                  key: Key('imported-${model.fileName}'),
                  children: [
                    Text(model.fileName, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      l10n.modelsImportedSize(
                        formatBytes(model.sizeBytes, l10n),
                        formatBytes(model.ramBytes, l10n),
                      ),
                      style: _muted(theme, theme.textTheme.bodyMedium),
                    ),
                    _RamWarning(
                      fit: _viewModel.ramFit(model.ramBytes),
                      viewModel: _viewModel,
                    ),
                    const SizedBox(height: 8),
                    _StoredActions(
                      model: model,
                      viewModel: _viewModel,
                      onDelete: _confirmDelete,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 12),
              OutlinedButton.icon(
                key: const Key('import-model'),
                onPressed: _viewModel.isImporting
                    ? null
                    : _viewModel.importModel,
                icon: _viewModel.isImporting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Iconsax.import, size: 18),
                label: Text(
                  _viewModel.isImporting
                      ? l10n.modelsImporting
                      : l10n.modelsImport,
                ),
              ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }

  Widget _heading(ThemeData theme, String text) => Padding(
    padding: const EdgeInsetsDirectional.only(top: 24, bottom: 12, start: 4),
    child: Text(
      text,
      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    ),
  );
}

/// The catalog's descriptions, in the app's language.
extension on CuratedModel {
  String localizedDescription(AppLocalizations l10n) => switch (id) {
    'qwen2.5-0.5b-instruct-q4_k_m' => l10n.modelDescriptionQwenSmall,
    'qwen2.5-0.5b-instruct-q8_0' => l10n.modelDescriptionQwenSmallQ8,
    'llama-3.2-1b-instruct-q4_0' => l10n.modelDescriptionLlamaSmallQ4,
    'llama-3.2-1b-instruct-q4_k_m' => l10n.modelDescriptionLlamaSmall,
    'llama-3.2-1b-instruct-q8_0' => l10n.modelDescriptionLlamaSmallQ8,
    'qwen2.5-1.5b-instruct-q4_k_m' => l10n.modelDescriptionQwenMedium,
    'llama-3.2-3b-instruct-q4_k_m' => l10n.modelDescriptionLlamaMedium,
    'phi-3.5-mini-instruct-q4_k_m' => l10n.modelDescriptionPhi,
    _ => description,
  };
}

TextStyle? _muted(ThemeData theme, TextStyle? style) =>
    style?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.7));

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.viewModel});

  final ModelManagerViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final memory = viewModel.memoryInfo;
    final file = viewModel.hostModelFile;

    final String loaded;
    switch (viewModel.loadState) {
      case ModelLoadState.loading:
        loaded = l10n.modelsLoadingFile('$file');
      case ModelLoadState.loaded:
        loaded = viewModel.isGenerating
            ? l10n.modelsSummarizing('$file')
            : file!;
      case ModelLoadState.failed:
        loaded = l10n.modelLoadFailed('$file', '${viewModel.loadError}');
      case ModelLoadState.unloaded:
        loaded = l10n.modelsNoneLoaded;
    }

    return _Card(
      footer: Text(
        l10n.modelsLoadingNote,
        style: _muted(theme, theme.textTheme.bodySmall),
      ),
      children: [
        _StatusRow(
          icon: Iconsax.driver,
          label: l10n.modelsStorageUsed,
          value: formatBytes(viewModel.usedBytes, l10n),
          valueKey: const Key('storage-used'),
        ),
        _StatusRow(
          icon: Iconsax.ram,
          label: l10n.modelsDeviceRam,
          value: memory == null
              ? l10n.modelsRamUnknown
              : l10n.modelsRamFree(
                  formatBytes(memory.availableBytes, l10n),
                  formatBytes(memory.totalBytes, l10n),
                ),
          valueKey: const Key('device-ram'),
        ),
        _StatusRow(
          icon: Iconsax.cpu,
          label: l10n.modelsInMemory,
          value: loaded,
          valueKey: const Key('loaded-model'),
        ),
        if (viewModel.loadState == ModelLoadState.loading)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: LinearProgressIndicator(),
          ),
        if (viewModel.loadState == ModelLoadState.loaded)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              key: const Key('unload'),
              onPressed: viewModel.isGenerating ? null : viewModel.unload,
              icon: const Icon(Iconsax.stop, size: 18),
              label: Text(l10n.modelsUnload),
            ),
          ),
      ],
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.valueKey,
  });

  final IconData icon;
  final String label;
  final String value;
  final Key valueKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          SizedBox(
            width: 104,
            child: Text(label, style: theme.textTheme.bodyMedium),
          ),
          Expanded(
            child: Text(
              value,
              key: valueKey,
              style: _muted(theme, theme.textTheme.bodyMedium),
            ),
          ),
        ],
      ),
    );
  }
}

class _CuratedModelCard extends StatelessWidget {
  const _CuratedModelCard({
    required this.model,
    required this.viewModel,
    required this.onDelete,
  });

  final CuratedModel model;
  final ModelManagerViewModel viewModel;
  final Future<void> Function(StoredModel model) onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final stored = viewModel.storedFor(model);
    final download = viewModel.downloadOf(model);
    final partial = viewModel.partialBytesOf(model);

    final Widget actions;
    if (download != null) {
      final percent = formatPercent(download.fraction, l10n);
      actions = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(
            key: Key('progress-${model.id}'),
            value: download.verifying ? null : download.fraction,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  download.verifying
                      ? l10n.modelsChecking
                      : l10n.modelsProgress(
                          formatBytes(download.receivedBytes, l10n),
                          formatBytes(download.totalBytes, l10n),
                          percent,
                        ),
                  style: theme.textTheme.bodySmall,
                ),
              ),
              TextButton(
                key: Key('cancel-${model.id}'),
                onPressed: download.verifying
                    ? null
                    : () => viewModel.cancelDownload(model),
                child: Text(l10n.dialogCancel),
              ),
            ],
          ),
        ],
      );
    } else if (stored != null) {
      actions = _StoredActions(
        model: stored,
        viewModel: viewModel,
        onDelete: onDelete,
      );
    } else {
      final resume = partial > 0
          ? l10n.modelsResume(formatPercent(partial / model.sizeBytes, l10n))
          : l10n.modelsDownload(formatBytes(model.sizeBytes, l10n));
      actions = Align(
        alignment: AlignmentDirectional.centerStart,
        child: FilledButton.icon(
          key: Key('download-${model.id}'),
          onPressed: () => viewModel.download(model),
          icon: const Icon(Iconsax.document_download, size: 18),
          label: Text(resume),
        ),
      );
    }

    return _Card(
      key: Key('curated-${model.id}'),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(model.name, style: theme.textTheme.titleMedium),
            ),
            if (model.recommended)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  l10n.modelsRecommended,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          l10n.modelsDetails(
            model.parameters,
            model.quantization,
            formatBytes(model.sizeBytes, l10n),
            formatBytes(model.ramBytes, l10n),
          ),
          style: _muted(theme, theme.textTheme.bodyMedium),
        ),
        const SizedBox(height: 4),
        Text(
          model.localizedDescription(l10n),
          style: theme.textTheme.bodyMedium,
        ),
        Text(
          l10n.modelsLicense(model.license),
          style: _muted(theme, theme.textTheme.bodySmall),
        ),
        _RamWarning(
          fit: viewModel.ramFit(model.ramBytes),
          viewModel: viewModel,
        ),
        const SizedBox(height: 8),
        actions,
      ],
    );
  }
}

class _StoredActions extends StatelessWidget {
  const _StoredActions({
    required this.model,
    required this.viewModel,
    required this.onDelete,
  });

  final StoredModel model;
  final ModelManagerViewModel viewModel;
  final Future<void> Function(StoredModel model) onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final selected = viewModel.isSelected(model);
    final inMemory = viewModel.isInMemory(model);
    final busy =
        viewModel.loadState == ModelLoadState.loading || viewModel.isGenerating;
    final speed = viewModel.speedOf(model);
    final buttons = Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (selected)
          Row(
            key: Key('in-use-${model.fileName}'),
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Iconsax.tick_circle,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 4),
              Text(
                l10n.modelsInUse,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          )
        else
          FilledButton.tonal(
            key: Key('use-${model.fileName}'),
            onPressed: () => viewModel.select(model),
            child: Text(l10n.modelsUse),
          ),
        if (inMemory)
          TextButton(
            key: Key('unload-${model.fileName}'),
            onPressed: busy ? null : viewModel.unload,
            child: Text(l10n.modelsUnload),
          )
        else
          TextButton(
            key: Key('load-${model.fileName}'),
            onPressed: busy ? null : () => viewModel.load(model),
            child: Text(l10n.modelsLoad),
          ),
        TextButton(
          key: Key('delete-${model.fileName}'),
          onPressed: busy ? null : () => onDelete(model),
          style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
          child: Text(l10n.dialogDelete),
        ),
      ],
    );
    if (speed == null) return buttons;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          key: Key('speed-${model.fileName}'),
          children: [
            Icon(
              Iconsax.flash_1,
              size: 16,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                l10n.modelsSpeed(formatNumber(speed, l10n, decimalDigits: 1)),
                style: _muted(theme, theme.textTheme.bodySmall),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        buttons,
      ],
    );
  }
}

class _RamWarning extends StatelessWidget {
  const _RamWarning({required this.fit, required this.viewModel});

  final RamFit fit;
  final ModelManagerViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final memory = viewModel.memoryInfo;
    if (memory == null || fit == RamFit.fits || fit == RamFit.unknown) {
      return const SizedBox.shrink();
    }
    final tooLarge = fit == RamFit.tooLarge;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(
            Iconsax.danger,
            size: 16,
            color: tooLarge ? theme.colorScheme.error : Colors.orange,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              tooLarge
                  ? l10n.modelsTooLarge(formatBytes(memory.totalBytes, l10n))
                  : l10n.modelsRamTight(
                      formatBytes(memory.availableBytes, l10n),
                    ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: tooLarge ? theme.colorScheme.error : Colors.orange,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({super.key, required this.children, this.footer});

  final List<Widget> children;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...children,
          if (footer != null) ...[const SizedBox(height: 8), footer!],
        ],
      ),
    );
  }
}
