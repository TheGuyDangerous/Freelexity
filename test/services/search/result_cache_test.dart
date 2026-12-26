import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/result_cache.dart';
import 'package:freelexity/utils/disk_cache.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/search/fake_search_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final found = [resultFrom('a.example', 'A', 'About a.', isLinkHidden: true)];
  late DateTime now;
  late ResultCache cache;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    now = DateTime(2026, 12, 26, 12);
    cache = ResultCache(clock: () => now);
  });

  test('results survive a restart for a day', () async {
    await cache.put('key', 'why is the sky blue', found);

    final kept = await cache.get('key', 'why is the sky blue');
    expect(kept!.single.toMap(), found.single.toMap());

    now = now.add(const Duration(hours: 25));
    expect(await cache.get('key', 'why is the sky blue'), isNull);
  });

  test('results of another version are searched again', () async {
    final old = DiskCache(
      ResultCache.prefsKey,
      maxEntries: 5,
      maxAge: const Duration(days: 1),
      clock: () => now,
    );
    await old.put('key', '[{"title":"A","provider":"brave"}]');

    expect(await cache.get('key', 'why is the sky blue'), isNull);
  });

  test('news is not kept', () async {
    await cache.put('key', 'news today', found);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), isEmpty);
  });

  test('incognito mode neither reads nor writes', () async {
    await cache.put('old', 'why is the sky blue', found);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('incognitoMode', true);

    await cache.put('new', 'why is grass green', found);

    expect(await cache.get('old', 'why is the sky blue'), isNull);
    expect(prefs.getString(ResultCache.prefsKey), isNot(contains('new')));
  });
}
