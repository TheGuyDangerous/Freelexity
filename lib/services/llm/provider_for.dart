import 'claude/claude_provider.dart';
import 'groq/groq_provider.dart';
import 'llm_settings.dart';
import 'local_server/local_server_provider.dart';
import 'on_device/on_device_provider.dart';
import 'on_device/storage/model_fingerprint.dart';
import 'on_device/storage/model_store.dart';
import 'summarization_provider.dart';

Future<SummarizationProvider> providerFor(
  LlmSettings settings, {
  ModelStore? store,
}) async {
  switch (settings.provider) {
    case SummarizationProviderType.claude:
      return ClaudeProvider(model: settings.claudeModel);
    case SummarizationProviderType.groq:
      return GroqProvider();
    case SummarizationProviderType.localServer:
      return LocalServerProvider(
        endpoint: settings.serverEndpoint,
        model: settings.serverModel,
        apiKey: settings.serverApiKey,
      );
    case SummarizationProviderType.onDevice:
      final file = settings.onDeviceModelFile;
      final path = file == null
          ? null
          : await (store ?? ModelStore()).pathFor(file);
      return OnDeviceProvider(
        modelPath: path,
        fingerprint: path == null ? null : await modelFingerprint(path),
      );
  }
}
