import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search_history.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

void main() {
  final now = DateTime(2026, 12, 26, 9, 30);
  final history = SearchHistory(clock: () => now);

  Future<List<Map<String, dynamic>>> stored() async {
    final prefs = await SharedPreferences.getInstance();
    return [
      for (final entry
          in prefs.getStringList(SearchHistory.prefsKey) ?? <String>[])
        jsonDecode(entry) as Map<String, dynamic>,
    ];
  }

  test('adds an answer at the top, with the time it was asked', () async {
    SharedPreferences.setMockInitialValues({
      SearchHistory.prefsKey: [
        jsonEncode({'query': 'older', 'timestamp': '2026-12-01T08:00:00.000'}),
      ],
    });

    expect(
      await history.add(query: 'capital of France', summary: 'Paris.'),
      isTrue,
    );

    final entries = await stored();
    expect(entries.map((e) => e['query']), ['capital of France', 'older']);
    expect(entries.first['summary'], 'Paris.');
    expect(entries.first['timestamp'], now.toIso8601String());
  });

  test('saves nothing in incognito mode', () async {
    SharedPreferences.setMockInitialValues({'incognitoMode': true});

    expect(await history.add(query: 'secret', summary: 'Hidden.'), isFalse);

    expect(await stored(), isEmpty);
  });

  test('does not add the same answer twice in a row', () async {
    SharedPreferences.setMockInitialValues({});

    await history.add(query: 'jaguar speed', summary: 'About 80 km/h.');
    expect(
      await history.add(query: 'jaguar speed', summary: 'About 80 km/h.'),
      isFalse,
    );
    expect(
      await history.add(query: 'jaguar speed', summary: 'Up to 80 km/h.'),
      isTrue,
    );

    expect((await stored()).map((e) => e['summary']), [
      'Up to 80 km/h.',
      'About 80 km/h.',
    ]);
  });

  test('keeps entries another Flutter engine wrote meanwhile', () async {
    SharedPreferences.setMockInitialValues({});
    // This engine has read its preferences already...
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(SearchHistory.prefsKey), isNull);
    // ...when the assistant overlay's engine writes its answer to the store.
    await SharedPreferencesStorePlatform.instance.setValue(
      'StringList',
      'flutter.${SearchHistory.prefsKey}',
      [
        jsonEncode({
          'query': 'asked the assistant',
          'summary': 'Spoken answer.',
          'timestamp': '2026-12-26T09:00:00.000',
        }),
      ],
    );

    await history.add(query: 'typed in the app', summary: 'Typed answer.');

    expect((await stored()).map((e) => e['query']), [
      'typed in the app',
      'asked the assistant',
    ]);
  });
}
