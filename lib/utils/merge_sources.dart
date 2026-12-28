typedef Sources = List<Map<String, dynamic>>;

Sources mergeSources(Sources? shown, Sources found, {required bool mayGrow}) {
  final known = shown ?? found;
  return [
    for (final source in mayGrow ? found : known)
      {
        ...?_same(source, known),
        for (final MapEntry(:key, :value)
            in (_same(source, found) ?? const {}).entries)
          if (value != null && value != '') key: value,
      },
  ];
}

Map<String, dynamic>? _same(Map<String, dynamic> source, Sources sources) =>
    sources.where((other) => other['url'] == source['url']).firstOrNull ??
    sources.where((other) => _hasSameText(other, source)).firstOrNull;

bool _hasSameText(Map<String, dynamic> one, Map<String, dynamic> other) =>
    one['description'] != null &&
    one['title'] == other['title'] &&
    one['description'] == other['description'];
