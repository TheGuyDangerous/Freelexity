import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/answer_model.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/widgets/common/glass/show_glass_sheet.dart';
import 'package:freelexity/widgets/model_picker/model_button.dart';
import 'package:freelexity/widgets/model_picker/model_group.dart';
import 'package:material_ui/material_ui.dart';

import '../stage.dart';
import 'thread.dart';

const _claude = [
  ('claude-opus-5-5', 'Opus 5.5'),
  ('claude-sonnet-5-5', 'Sonnet 5.5'),
  ('claude-haiku-5-5', 'Haiku 5.5'),
  ('claude-opus-5', 'Opus 5'),
];

Future<void> showModelSheet(Stage stage) async {
  await stage.open(sampleThread());
  await stage.tap(find.byType(ModelButton).last);
  await stage.picture('model_sheet');
  stage.navigator.pop();
  await stage.rest();
  final models = [
    for (final (id, name) in _claude)
      AnswerModel(
        provider: SummarizationProviderType.claude,
        id: id,
        name: name,
      ),
  ];
  final sheet = showGlassSheet<void>(
    context: stage.tester.element(find.byType(ModelButton).last),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: ModelGroup(
        provider: SummarizationProviderType.claude,
        models: models,
        selected: models[1],
        onSelected: (_) {},
      ),
    ),
  );
  await stage.rest();
  await stage.picture('claude_models');
  stage.navigator.pop();
  await sheet;
}
