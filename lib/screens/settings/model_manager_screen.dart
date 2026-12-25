import 'package:flutter/material.dart';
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
        title: Text('Delete ${model.displayName}?'),
        content: Text('This frees ${formatBytes(model.sizeBytes, l10n)}.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const Key('confirm-delete'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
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
      appBar: AppBar(title: const Text('On-device models')),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          if (!_viewModel.isLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          final imported = _viewModel.importedModels;
          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            children: [
              _StatusCard(viewModel: _viewModel),
              const SizedBox(height: 12),
              Text(
                'Keep this screen open while a model downloads. An '
                'interrupted download resumes where it stopped.',
                style: _muted(theme, theme.textTheme.bodySmall),
              ),
              _heading(theme, 'Download a model'),
              for (final model in curatedModels) ...[
                _CuratedModelCard(
                  model: model,
                  viewModel: _viewModel,
                  onDelete: _confirmDelete,
                ),
                const SizedBox(height: 12),
              ],
              _heading(theme, 'Your own GGUF models'),
              if (imported.isEmpty)
                Text(
                  'Import any GGUF chat model from your files. Small '
                  'instruct models (up to about 4B parameters, Q4) work best.',
                  style: _muted(theme, theme.textTheme.bodyMedium),
                ),
              for (final model in imported) ...[
                _Card(
                  key: Key('imported-${model.fileName}'),
                  children: [
                    Text(model.fileName, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      '${formatBytes(model.sizeBytes, l10n)} · needs about '
                      '${formatBytes(model.ramBytes, l10n)} of RAM (estimated)',
                      style: _muted(theme, theme.textTheme.bodyMedium),
                    ),
                    _RamWarning(
                        fit: _viewModel.ramFit(model.ramBytes),
                        viewModel: _viewModel),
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
                onPressed:
                    _viewModel.isImporting ? null : _viewModel.importModel,
                icon: _viewModel.isImporting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Iconsax.import, size: 18),
                label: Text(_viewModel.isImporting
                    ? 'Importing...'
                    : 'Import a GGUF file'),
              ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }

  Widget _heading(ThemeData theme, String text) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 12, left: 4),
        child: Text(text,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600)),
      );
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
        loaded = 'Loading $file...';
      case ModelLoadState.loaded:
        loaded = viewModel.isGenerating ? '$file (summarizing)' : file!;
      case ModelLoadState.failed:
        loaded = 'Could not load $file: ${viewModel.loadError}';
      case ModelLoadState.unloaded:
        loaded = 'None. A model loads on the first search, or tap Load.';
    }

    return _Card(
      footer: Text(
        'Loading keeps the model in RAM for faster searches; unload it to '
        'free the memory.',
        style: _muted(theme, theme.textTheme.bodySmall),
      ),
      children: [
        _StatusRow(
          icon: Iconsax.driver,
          label: 'Storage used',
          value: formatBytes(viewModel.usedBytes, l10n),
          valueKey: const Key('storage-used'),
        ),
        _StatusRow(
          icon: Iconsax.ram,
          label: 'Device RAM',
          value: memory == null
              ? 'Not reported on this device'
              : '${formatBytes(memory.availableBytes, l10n)} free of ${formatBytes(memory.totalBytes, l10n)}',
          valueKey: const Key('device-ram'),
        ),
        _StatusRow(
          icon: Iconsax.cpu,
          label: 'In memory',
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
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              key: const Key('unload'),
              onPressed: viewModel.isGenerating ? null : viewModel.unload,
              icon: const Icon(Iconsax.stop, size: 18),
              label: const Text('Unload'),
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
            child: Text(value,
                key: valueKey,
                style: _muted(theme, theme.textTheme.bodyMedium)),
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
                      ? 'Checking the file...'
                      : '${formatBytes(download.receivedBytes, l10n)} of '
                          '${formatBytes(download.totalBytes, l10n)} ($percent)',
                  style: theme.textTheme.bodySmall,
                ),
              ),
              TextButton(
                key: Key('cancel-${model.id}'),
                onPressed: download.verifying
                    ? null
                    : () => viewModel.cancelDownload(model),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ],
      );
    } else if (stored != null) {
      actions = _StoredActions(
          model: stored, viewModel: viewModel, onDelete: onDelete);
    } else {
      final resume = partial > 0
          ? 'Resume (${formatPercent(partial / model.sizeBytes, l10n)})'
          : 'Download ${formatBytes(model.sizeBytes, l10n)}';
      actions = Align(
        alignment: Alignment.centerLeft,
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
                child: Text('Recommended',
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: theme.colorScheme.primary)),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '${model.parameters} · ${model.quantization} · '
          '${formatBytes(model.sizeBytes, l10n)} · needs about '
          '${formatBytes(model.ramBytes, l10n)} of RAM',
          style: _muted(theme, theme.textTheme.bodyMedium),
        ),
        const SizedBox(height: 4),
        Text(model.description, style: theme.textTheme.bodyMedium),
        Text('License: ${model.license}',
            style: _muted(theme, theme.textTheme.bodySmall)),
        _RamWarning(
            fit: viewModel.ramFit(model.ramBytes), viewModel: viewModel),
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
    final selected = viewModel.isSelected(model);
    final inMemory = viewModel.isInMemory(model);
    final busy =
        viewModel.loadState == ModelLoadState.loading || viewModel.isGenerating;
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (selected)
          Row(
            key: Key('in-use-${model.fileName}'),
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Iconsax.tick_circle,
                  size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 4),
              Text('In use',
                  style: theme.textTheme.labelLarge
                      ?.copyWith(color: theme.colorScheme.primary)),
            ],
          )
        else
          FilledButton.tonal(
            key: Key('use-${model.fileName}'),
            onPressed: () => viewModel.select(model),
            child: const Text('Use'),
          ),
        if (inMemory)
          TextButton(
            key: Key('unload-${model.fileName}'),
            onPressed: busy ? null : viewModel.unload,
            child: const Text('Unload'),
          )
        else
          TextButton(
            key: Key('load-${model.fileName}'),
            onPressed: busy ? null : () => viewModel.load(model),
            child: const Text('Load'),
          ),
        TextButton(
          key: Key('delete-${model.fileName}'),
          onPressed: busy ? null : () => onDelete(model),
          style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
          child: const Text('Delete'),
        ),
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
          Icon(Iconsax.danger,
              size: 16,
              color: tooLarge ? theme.colorScheme.error : Colors.orange),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              tooLarge
                  ? 'Probably too large for this phone '
                      '(${formatBytes(memory.totalBytes, l10n)} of RAM).'
                  : 'Only ${formatBytes(memory.availableBytes, l10n)} of RAM is free '
                      'now; close other apps before loading.',
              style: theme.textTheme.bodySmall?.copyWith(
                  color: tooLarge ? theme.colorScheme.error : Colors.orange),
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
        border:
            Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.1)),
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
