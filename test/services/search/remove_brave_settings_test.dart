import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/remove_brave_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<Map<String, Object?>> after(Map<String, Object> stored) async {
    SharedPreferences.setMockInitialValues(stored);
    await removeBraveSettings();
    final prefs = await SharedPreferences.getInstance();
    return {for (final key in prefs.getKeys()) key: prefs.get(key)};
  }

  test('forgets the key and moves the choice to Google', () async {
    expect(
      await after({
        'braveApiKey': 'secret',
        'searchProvider': 'brave',
        'useGoogleSearch': false,
        'claudeModel': 'opus',
      }),
      {'searchProvider': 'google', 'claudeModel': 'opus'},
    );
    expect(await after({'useGoogleSearch': true}), {
      'searchProvider': 'google',
    });
  });

  test('writes nothing on a fresh install', () async {
    expect(await after({}), isEmpty);
  });
}
