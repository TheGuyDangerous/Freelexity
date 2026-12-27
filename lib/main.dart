import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app/my_app.dart';
import 'l10n/locale_provider.dart';
import 'screens/assistant/run_assistant.dart';
import 'services/llm/on_device/downloads/download_restore.dart';
import 'services/llm/on_device/downloads/model_downloads.dart';
import 'services/llm/clean_up_old_settings.dart';
import 'services/search/remove_brave_settings.dart';
import 'theme/theme_provider.dart';
import 'utils/constants.dart';
import 'utils/liquid_glass.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConstants.initialize();
  await LiquidGlass.load();
  await cleanUpOldSettings();
  await removeBraveSettings();
  final localeProvider = await LocaleProvider.load(syncWithAndroid: true);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
        ChangeNotifierProvider.value(value: localeProvider),
      ],
      child: const MyApp(),
    ),
  );
  await ModelDownloads.instance.restore();
}

@pragma('vm:entry-point')
void assistantMain() => runAssistant();
