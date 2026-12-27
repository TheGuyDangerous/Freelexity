import '../../../l10n/l10n.dart';
import '../summarization_provider.dart';
import 'connection_test_result.dart';
import 'local_server_api.dart';
import 'local_server_models.dart';

Future<ConnectionTestResult> testServer(
  LocalServerApi Function() open, {
  required String model,
  required Duration timeout,
}) async {
  try {
    final api = open();
    final models = await loadServerModels(api, timeout);
    return checkServerModels(models, base: api.base, wanted: model);
  } catch (e) {
    final message = e is SummarizationException
        ? e.message
        : L10n.current.localServerTestFailed('$e');
    return ConnectionTestResult(success: false, message: message);
  }
}
