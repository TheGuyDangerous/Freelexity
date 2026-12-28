import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../common/field_decoration.dart';
import 'server_model_picker.dart';

class ServerModelField extends StatelessWidget {
  final TextEditingController controller;
  final List<String> models;
  final ValueChanged<String> onChanged;

  const ServerModelField({
    super.key,
    required this.controller,
    required this.models,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const Key('server-model'),
      controller: controller,
      autocorrect: false,
      decoration: fieldDecoration(
        context.l10n.summarizationServerModel,
        hint: 'llama3.2:1b',
        suffix: models.isEmpty
            ? null
            : ServerModelPicker(
                models: models,
                selected: controller.text,
                onSelected: (model) {
                  controller.text = model;
                  onChanged(model);
                },
              ),
      ),
      onChanged: onChanged,
    );
  }
}
