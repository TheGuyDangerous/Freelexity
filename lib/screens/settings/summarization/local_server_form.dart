import 'package:material_ui/material_ui.dart';

import '../../../services/llm/llm_settings.dart';

class LocalServerForm {
  final TextEditingController endpoint = TextEditingController();
  final TextEditingController model = TextEditingController();
  final TextEditingController apiKey = TextEditingController();

  void fill(LlmSettings settings) {
    endpoint.text = settings.serverEndpoint;
    model.text = settings.serverModel;
    apiKey.text = settings.serverApiKey;
  }

  void dispose() {
    endpoint.dispose();
    model.dispose();
    apiKey.dispose();
  }
}
