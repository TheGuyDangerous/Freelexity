import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/license/license_screen.dart';
import 'package:freelexity/screens/settings/assistant/assistant_settings_screen.dart';
import 'package:freelexity/screens/settings/settings_screen.dart';
import 'package:freelexity/widgets/common/glass/glass_slider.dart';
import 'package:freelexity/widgets/common/glass/glass_switch.dart';
import 'package:freelexity/widgets/home/home_tabs.dart';
import 'package:freelexity/widgets/settings/claude/claude_key_card.dart';
import 'package:freelexity/widgets/settings/settings_list.dart';
import 'package:freelexity/widgets/settings/settings_save_button.dart';
import 'package:material_ui/material_ui.dart';

import '../../../test/helpers/assistant/fake_assistant_phone.dart';
import '../stage.dart';

Future<void> showSettings(Stage stage) async {
  await stage.showTab(HomeTabs.settings);
  await stage.picture('settings');
  final list = find.byType(SettingsList);
  await stage.tester.drag(list, const Offset(0, -560));
  await stage.rest();
  await stage.picture('settings_scrolled');
  await stage.tester.drag(list, const Offset(0, -2000));
  await stage.rest();
  await stage.picture('settings_end');
  await stage.tester.drag(list, const Offset(0, 4000));
  await stage.rest();
}

Future<void> showSettingsTouched(Stage stage) async {
  await stage.showTab(HomeTabs.settings);
  final key = find.descendant(
    of: find.byType(ClaudeKeyCard),
    matching: find.byType(TextField),
  );
  final field = stage.tester.widget<TextField>(key).controller!;
  field.text = 'a key';
  await stage.rest();
  final incognito = find.byType(GlassSwitch).at(1);
  await Scrollable.ensureVisible(
    stage.tester.element(incognito),
    alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
  );
  await stage.rest();
  await stage.touch('tap', stage.tester.getCenter(incognito));
  await stage.rest();
  await stage.picture('settings_unsaved');
  field.clear();
  final save = find.byType(SettingsSaveButton);
  await stage.touch('tap', stage.tester.getCenter(save));
  await stage.rest();
}

Future<void> showSettingsPage(Stage stage) async {
  await stage.open(const SettingsScreen());
  await stage.picture('settings_page');
}

Future<void> showAssistantSettings(Stage stage) async {
  await stage.open(
    AssistantSettingsScreen(
      setup: FakeAssistantSetup(),
      voices: FakeSystemVoices(),
    ),
  );
  await stage.picture('assistant_settings');
  await stage.tester.drag(find.byType(ListView), const Offset(0, -2000));
  await stage.rest();
  final knob = stage.tester.getCenter(find.byType(GlassSlider));
  await stage.touch('drag', knob - const Offset(28, 0), [
    knob.dx + 60,
    knob.dy,
  ]);
  await stage.rest();
  await stage.picture('assistant_settings_end');
}

Future<void> showAbout(Stage stage) async {
  await stage.open(const LicenseScreen());
  await stage.picture('about');
}
