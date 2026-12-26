import 'package:material_ui/material_ui.dart';

import '../../../../services/llm/local_server/connection_test_result.dart';

class ConnectionResult extends StatelessWidget {
  final ConnectionTestResult result;

  const ConnectionResult({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        result.message,
        key: const Key('connection-result'),
        style: theme.textTheme.bodyMedium?.copyWith(
          color: result.success ? Colors.green : theme.colorScheme.error,
        ),
      ),
    );
  }
}
