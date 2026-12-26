import 'dart:convert';

import '../../../l10n/l10n.dart';
import '../summarization_provider.dart';
import 'connection_test_result.dart';
import 'local_server_api.dart';

Future<List<String>> loadServerModels(
  LocalServerApi api,
  Duration timeout,
) async {
  final openAi = await api.get('/v1/models', timeout: timeout);
  if (openAi.statusCode == 200) {
    final ids = _readNames(openAi.body, list: 'data', field: 'id');
    if (ids != null) return ids;
  }

  final ollama = await api.get('/api/tags', timeout: timeout);
  if (ollama.statusCode == 200) {
    final names = _readNames(ollama.body, list: 'models', field: 'name');
    if (names != null) return names;
  }

  throw SummarizationException(
    L10n.current.localServerNoModelList('${api.base}', '${openAi.statusCode}'),
  );
}

ConnectionTestResult checkServerModels(
  List<String> models, {
  required Uri base,
  required String wanted,
}) {
  if (models.isEmpty) {
    return ConnectionTestResult(
      success: false,
      message: L10n.current.localServerNoModels('$base'),
    );
  }
  if (wanted.isNotEmpty && !_offers(models, wanted)) {
    return ConnectionTestResult(
      success: false,
      models: models,
      message: L10n.current.localServerModelMissing('$base', wanted),
    );
  }
  return ConnectionTestResult(
    success: true,
    models: models,
    message: L10n.current.localServerConnected('$base', models.length),
  );
}

bool _offers(List<String> models, String name) =>
    models.contains(name) ||
    (!name.contains(':') && models.contains('$name:latest'));

List<String>? _readNames(
  String body, {
  required String list,
  required String field,
}) {
  try {
    final data = jsonDecode(body);
    if (data is! Map<String, dynamic>) return null;
    final items = data[list];
    if (items is! List) return null;
    final names = <String>{};
    for (final item in items) {
      if (item is Map && item[field] is String) {
        names.add(item[field] as String);
      }
    }
    return names.toList();
  } on FormatException {
    return null;
  }
}
