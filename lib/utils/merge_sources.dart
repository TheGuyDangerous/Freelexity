typedef Sources = List<Map<String, dynamic>>;

Sources mergeSources(Sources? shown, Sources found, {required bool mayGrow}) {
  final known = {for (final row in shown ?? found) row['url']: row};
  final fresh = {for (final row in found) row['url']: row};
  return [
    for (final url in mayGrow ? fresh.keys : known.keys)
      {
        ...?known[url],
        for (final MapEntry(:key, :value) in (fresh[url] ?? {}).entries)
          if (value != null && value != '') key: value,
      },
  ];
}
