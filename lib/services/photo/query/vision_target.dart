import '../../llm/llm_settings.dart';
import '../../llm/local_server/local_server_provider.dart';

class VisionTarget {
  final Uri url;
  final String model;
  final String apiKey;
  final bool isLocal;

  const VisionTarget({
    required this.url,
    required this.model,
    required this.apiKey,
    required this.isLocal,
  });

  static VisionTarget? localServer(LlmSettings settings) {
    if (settings.provider != SummarizationProviderType.localServer) return null;
    final base = LocalServerProvider.tryNormalizeEndpoint(
      settings.serverEndpoint,
    );
    final model = settings.serverModel.trim();
    if (base == null || model.isEmpty) return null;
    return VisionTarget(
      url: base.replace(path: '${base.path}/v1/chat/completions'),
      model: model,
      apiKey: settings.serverApiKey.trim(),
      isLocal: true,
    );
  }

  Map<String, String> get headers => {
    'Content-Type': 'application/json',
    if (apiKey.isNotEmpty) 'Authorization': 'Bearer $apiKey',
  };
}
