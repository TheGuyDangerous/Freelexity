import 'package:material_ui/material_ui.dart';
import 'package:iconsax/iconsax.dart';

import '../../l10n/l10n.dart';
import '../../services/llm/llm_settings.dart';
import '../../utils/byte_format.dart';
import 'model_manager_screen.dart';
import 'summarization_settings_view_model.dart';

/// Names and explanations of the providers, for settings UI.
extension SummarizationProviderLabels on SummarizationProviderType {
  String label(AppLocalizations l10n) => switch (this) {
    SummarizationProviderType.groq => l10n.summarizationProviderGroq,
    SummarizationProviderType.localServer =>
      l10n.summarizationProviderLocalServer,
    SummarizationProviderType.onDevice => l10n.summarizationProviderOnDevice,
  };

  String description(AppLocalizations l10n) => switch (this) {
    SummarizationProviderType.groq => l10n.summarizationProviderGroqDescription,
    SummarizationProviderType.localServer =>
      l10n.summarizationProviderLocalServerDescription,
    SummarizationProviderType.onDevice =>
      l10n.summarizationProviderOnDeviceDescription,
  };

  IconData get icon => switch (this) {
    SummarizationProviderType.groq => Iconsax.cloud,
    SummarizationProviderType.localServer => Iconsax.monitor,
    SummarizationProviderType.onDevice => Iconsax.mobile,
  };
}

/// Lets the user choose where search summaries come from and set up the
/// local server or on-device model.
class SummarizationSettingsScreen extends StatefulWidget {
  const SummarizationSettingsScreen({
    super.key,
    this.viewModel,
    this.modelManagerBuilder,
  });

  /// Injected in tests; the screen creates (and disposes) its own otherwise.
  final SummarizationSettingsViewModel? viewModel;

  /// Builds the model manager page; tests replace it.
  final WidgetBuilder? modelManagerBuilder;

  @override
  State<SummarizationSettingsScreen> createState() =>
      _SummarizationSettingsScreenState();
}

class _SummarizationSettingsScreenState
    extends State<SummarizationSettingsScreen> {
  late final SummarizationSettingsViewModel _viewModel =
      widget.viewModel ?? SummarizationSettingsViewModel();
  final _endpointController = TextEditingController();
  final _modelController = TextEditingController();
  final _apiKeyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel.load().then((_) {
      // The controllers are gone if the screen closed while loading.
      if (!mounted) return;
      final settings = _viewModel.settings;
      _endpointController.text = settings.serverEndpoint;
      _modelController.text = settings.serverModel;
      _apiKeyController.text = settings.serverApiKey;
    });
  }

  @override
  void dispose() {
    _endpointController.dispose();
    _modelController.dispose();
    _apiKeyController.dispose();
    if (widget.viewModel == null) _viewModel.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    await _viewModel.testConnection();
    final model = _viewModel.settings.serverModel;
    if (mounted && _modelController.text != model) {
      _modelController.text = model;
    }
  }

  Future<void> _openModelManager() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder:
            widget.modelManagerBuilder ?? (_) => const ModelManagerScreen(),
      ),
    );
    await _viewModel.refreshOnDeviceModel();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(title: Text(l10n.summarizationTitle)),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          if (!_viewModel.isLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          final provider = _viewModel.settings.provider;
          return ListView(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 16) +
                MediaQuery.paddingOf(context),
            children: [
              Text(
                l10n.summarizationIntro,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 16),
              for (final type in SummarizationProviderType.values) ...[
                _ProviderOption(
                  type: type,
                  selected: type == provider,
                  onTap: () => _viewModel.setProvider(type),
                ),
                const SizedBox(height: 12),
              ],
              if (provider == SummarizationProviderType.localServer)
                _buildServerSection(theme),
              if (provider == SummarizationProviderType.onDevice)
                _buildOnDeviceSection(theme),
            ],
          );
        },
      ),
    );
  }

  Widget _buildServerSection(ThemeData theme) {
    final result = _viewModel.testResult;
    final models = _viewModel.serverModels;
    final l10n = context.l10n;
    return _Panel(
      title: l10n.summarizationProviderLocalServer,
      children: [
        TextField(
          key: const Key('server-endpoint'),
          controller: _endpointController,
          keyboardType: TextInputType.url,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: l10n.summarizationServerAddress,
            hintText: 'http://192.168.1.10:11434',
          ),
          onChanged: _viewModel.setServerEndpoint,
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('server-model'),
          controller: _modelController,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: l10n.summarizationServerModel,
            hintText: 'llama3.2:1b',
            suffixIcon: models.isEmpty
                ? null
                : PopupMenuButton<String>(
                    key: const Key('server-model-picker'),
                    icon: const Icon(Icons.arrow_drop_down),
                    tooltip: l10n.summarizationServerModelsTooltip,
                    onSelected: (model) {
                      _modelController.text = model;
                      _viewModel.setServerModel(model);
                    },
                    itemBuilder: (_) => [
                      for (final model in models)
                        PopupMenuItem(value: model, child: Text(model)),
                    ],
                  ),
          ),
          onChanged: _viewModel.setServerModel,
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('server-api-key'),
          controller: _apiKeyController,
          obscureText: true,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: l10n.summarizationServerApiKey,
          ),
          onChanged: _viewModel.setServerApiKey,
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          key: const Key('test-connection'),
          onPressed: _viewModel.isTesting ? null : _testConnection,
          icon: _viewModel.isTesting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Iconsax.wifi, size: 18),
          label: Text(l10n.summarizationTestConnection),
        ),
        if (result != null) ...[
          const SizedBox(height: 12),
          Text(
            result.message,
            key: const Key('connection-result'),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: result.success ? Colors.green : theme.colorScheme.error,
            ),
          ),
        ],
        const SizedBox(height: 16),
        Text(
          l10n.summarizationServerHelp,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildOnDeviceSection(ThemeData theme) {
    if (!_viewModel.onDeviceSupported) {
      return _Panel(
        title: context.l10n.summarizationOnDeviceTitle,
        children: [
          Row(
            key: const Key('on-device-unsupported'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Iconsax.warning_2, color: theme.colorScheme.error),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.l10n.onDeviceUnsupportedCpu,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ],
      );
    }
    final model = _viewModel.onDeviceModel;
    final missing =
        model == null && _viewModel.settings.onDeviceModelFile != null;
    final l10n = context.l10n;
    final String title;
    final String subtitle;
    if (model != null) {
      title = model.displayName;
      subtitle = l10n.summarizationModelSize(
        formatBytes(model.sizeBytes, l10n),
        formatBytes(model.ramBytes, l10n),
      );
    } else if (missing) {
      title = l10n.summarizationModelMissing;
      subtitle = l10n.summarizationModelMissingHint;
    } else {
      title = l10n.summarizationNoModel;
      subtitle = l10n.summarizationNoModelHint;
    }
    return _Panel(
      title: l10n.summarizationOnDeviceTitle,
      children: [
        Text(
          title,
          key: const Key('on-device-model'),
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          key: const Key('manage-models'),
          onPressed: _openModelManager,
          icon: const Icon(Iconsax.cpu, size: 18),
          label: Text(l10n.summarizationManageModels),
        ),
      ],
    );
  }
}

class _ProviderOption extends StatelessWidget {
  const _ProviderOption({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final SummarizationProviderType type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    return Material(
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected
              ? scheme.primary
              : scheme.outline.withValues(alpha: 0.1),
          width: selected ? 2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        key: Key('provider-${type.storageValue}'),
        selected: selected,
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: scheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(type.icon, color: scheme.primary, size: 20),
        ),
        title: Text(
          type.label(l10n),
          style: theme.textTheme.titleMedium?.copyWith(color: scheme.onSurface),
        ),
        subtitle: Text(
          type.description(l10n),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        trailing: Icon(
          selected ? Icons.check_circle : Icons.radio_button_unchecked,
          color: selected ? scheme.primary : scheme.outline,
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}
