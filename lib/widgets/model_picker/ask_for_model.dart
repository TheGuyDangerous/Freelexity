import 'package:flutter/widgets.dart';

import '../../services/llm/answer_models.dart';
import 'model_sheet.dart';

Future<bool> askForModel(BuildContext context) async {
  final models = AnswerModels();
  if (await models.selected() != null) return true;
  if (!context.mounted) return false;
  await ModelSheet.show(context);
  return await models.selected() != null;
}
