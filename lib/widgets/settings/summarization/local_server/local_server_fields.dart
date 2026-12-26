import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/summarization/local_server_form.dart';
import '../../../../screens/settings/summarization/summarization_settings_controller.dart';
import 'server_model_field.dart';

class LocalServerFields extends StatelessWidget {
  final SummarizationSettingsController controller;
  final LocalServerForm form;

  const LocalServerFields({
    super.key,
    required this.controller,
    required this.form,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('server-endpoint'),
          controller: form.endpoint,
          keyboardType: TextInputType.url,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: l10n.summarizationServerAddress,
            hintText: 'http://192.168.1.10:11434',
          ),
          onChanged: controller.setServerEndpoint,
        ),
        const SizedBox(height: 12),
        ServerModelField(
          controller: form.model,
          models: controller.serverModels,
          onChanged: controller.setServerModel,
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('server-api-key'),
          controller: form.apiKey,
          obscureText: true,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: l10n.summarizationServerApiKey,
          ),
          onChanged: controller.setServerApiKey,
        ),
      ],
    );
  }
}
