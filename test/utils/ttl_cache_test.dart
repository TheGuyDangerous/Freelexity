import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/utils/ttl_cache.dart';

void main() {
  late DateTime now;
  DateTime clock() => now;

  setUp(() => now = DateTime.utc(2026, 1, 1));

  TtlCache<String, int> cache({int maxEntries = 50}) => TtlCache(
        ttl: const Duration(minutes: 10),
        maxEntries: maxEntries,
        clock: clock,
      );

  test('returns a value until it expires', () {
    final c = cache()..set('flutter', 1);

    now = now.add(const Duration(minutes: 9, seconds: 59));
    expect(c.get('flutter'), 1);

    now = now.add(const Duration(seconds: 1));
    expect(c.get('flutter'), isNull);
    expect(c.length, 0, reason: 'expired entries are dropped');
  });

  test('missing keys return null', () {
    expect(cache().get('nothing'), isNull);
  });

  test('setting a key again replaces it and restarts its TTL', () {
    final c = cache()..set('q', 1);
    now = now.add(const Duration(minutes: 8));
    c.set('q', 2);
    now = now.add(const Duration(minutes: 8));
    expect(c.get('q'), 2);
  });

  test('drops the least recently used entry when full', () {
    final c = cache(maxEntries: 2)
      ..set('a', 1)
      ..set('b', 2);
    c.get('a'); // a is now more recent than b
    c.set('c', 3);

    expect(c.get('b'), isNull);
    expect(c.get('a'), 1);
    expect(c.get('c'), 3);
    expect(c.length, 2);
  });

  test('remove and clear', () {
    final c = cache()
      ..set('a', 1)
      ..set('b', 2)
      ..remove('a');
    expect(c.get('a'), isNull);
    c.clear();
    expect(c.length, 0);
  });
}
