import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ThemeProvider', () {
    test('starts dark with a blue seed', () {
      final provider = ThemeProvider();
      expect(provider.isDarkMode, isTrue);
      expect(provider.seedColor, Colors.blue);
      expect(provider.theme.useMaterial3, isTrue);
      expect(provider.theme.colorScheme.brightness, Brightness.dark);
    });

    test('toggleTheme switches to light and notifies listeners', () {
      final provider = ThemeProvider();
      var notified = 0;
      provider.addListener(() => notified++);

      provider.toggleTheme();

      expect(provider.isDarkMode, isFalse);
      expect(provider.theme.colorScheme.brightness, Brightness.light);
      expect(notified, greaterThanOrEqualTo(1));
    });

    test(
      'the black seed builds the pure-black theme with card and dialog themes',
      () {
        final provider = ThemeProvider()..updateSeedColor(Colors.black);
        final theme = provider.theme;

        expect(theme.scaffoldBackgroundColor, Colors.black);
        expect(theme.cardTheme.color, Colors.grey[900]);
        expect(theme.dialogTheme.backgroundColor, Colors.grey[900]);
        expect(theme.bottomNavigationBarTheme.backgroundColor, Colors.black);
      },
    );

    test('remembers the dark mode choice in preferences', () async {
      final provider = ThemeProvider();
      provider.toggleTheme();
      await Future<void>.delayed(Duration.zero);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('isDarkMode'), isFalse);
    });

    test('saves the seed color as its 32-bit ARGB value', () async {
      ThemeProvider().updateSeedColor(Colors.purple);
      await Future<void>.delayed(Duration.zero);

      final prefs = await SharedPreferences.getInstance();
      // The format saved by earlier versions, so their choice still loads.
      expect(prefs.getInt('seedColor'), 0xFF9C27B0);
      final reloaded = ThemeProvider();
      await Future<void>.delayed(Duration.zero);
      expect(reloaded.seedColor.toARGB32(), Colors.purple.toARGB32());
    });

    test('loads a saved seed color', () async {
      SharedPreferences.setMockInitialValues({
        'seedColor': Colors.green.toARGB32(),
      });
      final provider = ThemeProvider();
      await Future<void>.delayed(Duration.zero);

      expect(provider.seedColor.toARGB32(), Colors.green.toARGB32());
    });
  });
}
