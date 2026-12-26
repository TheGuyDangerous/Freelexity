import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/summary_cache.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late DateTime now;
  SummaryCache cache({int maxEntries = 50}) =>
      SummaryCache(maxEntries: maxEntries, clock: () => now);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    now = DateTime(2026, 12, 25, 12);
  });

  test('returns what was stored, across instances', () async {
    await cache().put('k', 'summary');

    expect(await cache().get('k'), 'summary');
    expect(await cache().get('other'), isNull);
  });

  test('keys differ by provider, query and content', () {
    String key(String provider, String query, String content) =>
        SummaryCache.keyFor(
          providerId: provider,
          query: query,
          content: content,
        );

    final base = key('claude:m', 'q', 'c');
    expect(key('claude:m', 'q', 'c'), base);
    expect(key('device:a.gguf', 'q', 'c'), isNot(base));
    expect(key('claude:m', 'q2', 'c'), isNot(base));
    expect(key('claude:m', 'q', 'c2'), isNot(base));
  });

  test('entries expire after a week', () async {
    await cache().put('k', 'old');

    now = now.add(const Duration(days: 7, minutes: 1));

    expect(await cache().get('k'), isNull);
  });

  test('keeps only the newest entries', () async {
    final small = cache(maxEntries: 2);
    await small.put('a', '1');
    now = now.add(const Duration(minutes: 1));
    await small.put('b', '2');
    now = now.add(const Duration(minutes: 1));
    await small.put('c', '3');

    expect(await small.get('a'), isNull);
    expect(await small.get('b'), '2');
    expect(await small.get('c'), '3');
  });

  test('a damaged cache is ignored instead of crashing', () async {
    SharedPreferences.setMockInitialValues({
      SummaryCache.prefsKey: '{not json',
    });

    expect(await cache().get('k'), isNull);
    await cache().put('k', 'fresh');
    expect(await cache().get('k'), 'fresh');
  });

  test('clear forgets everything', () async {
    await cache().put('k', 'v');

    await cache().clear();

    expect(await cache().get('k'), isNull);
  });
}
