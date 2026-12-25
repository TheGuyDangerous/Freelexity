/// A small in-memory cache whose entries expire after [ttl].
///
/// Holds at most [maxEntries]; when full, the least recently used entry is
/// dropped.
class TtlCache<K, V> {
  TtlCache({
    required this.ttl,
    this.maxEntries = 50,
    DateTime Function()? clock,
  })  : assert(maxEntries > 0),
        _clock = clock ?? DateTime.now;

  final Duration ttl;
  final int maxEntries;
  final DateTime Function() _clock;

  // Insertion ordered, so the first key is the least recently used one.
  final Map<K, _Entry<V>> _entries = {};

  int get length => _entries.length;

  /// The cached value for [key], or null when missing or expired.
  V? get(K key) {
    final entry = _entries.remove(key);
    if (entry == null) return null;
    if (!_clock().isBefore(entry.expiresAt)) return null;
    _entries[key] = entry;
    return entry.value;
  }

  void set(K key, V value) {
    _entries.remove(key);
    _entries[key] = _Entry(value, _clock().add(ttl));
    while (_entries.length > maxEntries) {
      _entries.remove(_entries.keys.first);
    }
  }

  void remove(K key) => _entries.remove(key);

  void clear() => _entries.clear();
}

class _Entry<V> {
  _Entry(this.value, this.expiresAt);

  final V value;
  final DateTime expiresAt;
}
