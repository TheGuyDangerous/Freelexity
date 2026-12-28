import 'package:material_ui/material_ui.dart';

import '../../models/answer_model.dart';
import '../../services/llm/answer_models.dart';
import '../../services/llm/claude/claude_models.dart';
import '../../services/llm/llm_changes.dart';
import '../../services/llm/llm_settings.dart';
import '../../services/llm/on_device/on_device_support.dart';
import '../../utils/liquid_glass.dart';
import '../common/glass/show_glass_sheet.dart';
import 'model_group.dart';
import 'model_sheet_title.dart';

class ModelSheet extends StatefulWidget {
  final bool? onDeviceSupported;

  const ModelSheet({super.key, this.onDeviceSupported});

  static Future<void> show(BuildContext context) => LiquidGlass.isAvailable
      ? showGlassSheet(context: context, child: const ModelSheet())
      : showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          showDragHandle: true,
          builder: (_) => const ModelSheet(),
        );

  @override
  State<ModelSheet> createState() => _ModelSheetState();
}

class _ModelSheetState extends State<ModelSheet> {
  final AnswerModels _answerModels = AnswerModels();
  Map<SummarizationProviderType, List<AnswerModel>> _models = const {};
  AnswerModel? _selected;

  bool get _onDeviceSupported =>
      widget.onDeviceSupported ?? onDeviceInferenceSupported();

  @override
  void initState() {
    super.initState();
    llmChanges.addListener(_load);
    _load();
    const ClaudeModels().refresh();
  }

  @override
  void dispose() {
    llmChanges.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final selected = await _answerModels.selected();
    final models = {
      for (final provider in SummarizationProviderType.values)
        if (_onDeviceSupported ||
            provider != SummarizationProviderType.onDevice)
          provider: await _answerModels.usable(provider),
    };
    if (!mounted) return;
    setState(() {
      _selected = selected;
      _models = models;
    });
  }

  Future<void> _choose(AnswerModel model) async {
    await _answerModels.choose(model);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
      children: [
        ModelSheetTitle(
          suggestsPhone:
              _onDeviceSupported && _models.isNotEmpty && _selected == null,
        ),
        for (final MapEntry(key: provider, value: models) in _models.entries)
          ModelGroup(
            provider: provider,
            models: models,
            selected: _selected,
            onSelected: _choose,
          ),
      ],
    );
  }
}
