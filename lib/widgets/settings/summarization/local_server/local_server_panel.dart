import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/summarization/local_server_form.dart';
import '../../../../screens/settings/summarization/summarization_settings_view_model.dart';
import '../../common/muted_style.dart';
import 'connection_result.dart';
import 'connection_test_button.dart';
import 'local_server_fields.dart';
import '../summarization_panel.dart';

class LocalServerPanel extends StatelessWidget {
  final SummarizationSettingsViewModel viewModel;
  final LocalServerForm form;
  final VoidCallback onTestConnection;

  const LocalServerPanel({
    super.key,
    required this.viewModel,
    required this.form,
    required this.onTestConnection,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final result = viewModel.testResult;

    return SummarizationPanel(
      title: l10n.summarizationProviderLocalServer,
      children: [
        LocalServerFields(viewModel: viewModel, form: form),
        const SizedBox(height: 16),
        ConnectionTestButton(
          isTesting: viewModel.isTesting,
          onPressed: onTestConnection,
        ),
        if (result != null) ConnectionResult(result: result),
        const SizedBox(height: 16),
        Text(
          l10n.summarizationServerHelp,
          style: mutedStyle(theme, theme.textTheme.bodySmall),
        ),
      ],
    );
  }
}
