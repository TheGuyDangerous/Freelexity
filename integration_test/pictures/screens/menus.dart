import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/assistant/assistant_settings_screen.dart';
import 'package:freelexity/screens/settings/summarization/summarization_settings_screen.dart';
import 'package:freelexity/widgets/common/glass/glass_menu_button.dart';
import 'package:freelexity/widgets/home/home_tabs.dart';
import 'package:freelexity/widgets/settings/assistant/voice/phone_voice_picker.dart';
import 'package:freelexity/widgets/settings/language/language_settings_tile.dart';
import 'package:freelexity/widgets/settings/settings_list.dart';
import 'package:freelexity/widgets/settings/summarization/local_server/connection_test_button.dart';
import 'package:freelexity/widgets/settings/theme/accent_color_tile.dart';
import 'package:material_ui/material_ui.dart';

import '../../../test/helpers/assistant/fake_assistant_phone.dart';
import '../../../test/helpers/settings/summarization_controller_setup.dart';
import '../stage.dart';

Future<void> _showOpen(Stage stage, Finder part, String name) async {
  await stage.touch('tap', stage.tester.getCenter(part));
  await stage.rest();
  await stage.picture(name);
  await stage.touch('tap', const Offset(20, 180));
  await stage.rest();
}

Future<void> _scrollToEnd(Stage stage, Type list) async {
  await stage.tester.drag(find.byType(list), const Offset(0, -4000));
  await stage.rest();
}

Future<void> showAccentColors(Stage stage) async {
  await stage.showTab(HomeTabs.settings);
  await _scrollToEnd(stage, SettingsList);
  await _showOpen(stage, find.byType(AccentColorTile), 'accent_colors');
}

Future<void> showLanguages(Stage stage) async {
  await stage.showTab(HomeTabs.settings);
  await _scrollToEnd(stage, SettingsList);
  await _showOpen(stage, find.byType(LanguageSettingsTile), 'languages');
}

Future<void> showVoices(Stage stage) async {
  await stage.open(AssistantSettingsScreen(setup: FakeAssistantSetup()));
  await _scrollToEnd(stage, ListView);
  await _showOpen(stage, find.byType(PhoneVoicePicker), 'voices');
}

Future<void> showServerModels(Stage stage) async {
  final controller = SummarizationControllerSetup().createController();
  await stage.open(SummarizationSettingsScreen(controller: controller));
  await stage.tap(find.byKey(const Key('provider-localServer')));
  final test = find.byType(ConnectionTestButton);
  await stage.touch('tap', stage.tester.getCenter(test));
  await stage.rest();
  await _showOpen(stage, find.byType(GlassMenuButton<String>), 'server_models');
}
