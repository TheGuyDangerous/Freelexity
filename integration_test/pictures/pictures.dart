import 'package:freelexity/main.dart' as app;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sample_settings.dart';
import 'screens/screens.dart';
import 'stage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  WidgetsApp.debugAllowBannerOverride = false;
  SharedPreferences.setMockInitialValues(sampleSettings);
  app.main();
  final stage = Stage();
  await stage.waitForHome();
  await _showAll(stage);
  await stage.desk.ask('finished');
}

Future<void> _showAll(Stage stage) async {
  final wanted = await stage.desk.wantedScreens();
  final looks = {
    'dark': () => stage.setLook('dark'),
    'light': () => stage.setLook('light', isDark: false),
    'large_text': () =>
        stage.setLook('large_text', text: 'accessibility-large'),
  };
  for (final setLook in looks.values) {
    await setLook();
    for (final MapEntry(key: name, value: show) in screens.entries) {
      if (wanted.isNotEmpty && !wanted.contains(name)) continue;
      await _show(stage, name, show);
    }
  }
}

Future<void> _show(
  Stage stage,
  String name,
  Future<void> Function(Stage) show,
) async {
  try {
    await show(stage);
  } catch (error, trace) {
    await stage.desk.ask('problem', ['$name: $error\n$trace']);
  }
  await stage.backHome();
}
