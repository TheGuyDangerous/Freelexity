import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../screens/settings/settings_controller.dart';
import 'sections/about_section.dart';
import 'sections/api_keys_section.dart';
import 'sections/assistant_section.dart';
import 'sections/disambiguation_section.dart';
import 'sections/language_section.dart';
import 'sections/privacy_section.dart';
import 'sections/search_section.dart';
import 'sections/speech_section.dart';
import 'sections/summarization_section.dart';
import 'sections/theme_section.dart';
import 'settings_header.dart';

class SettingsList extends StatelessWidget {
  final SettingsController controller;

  const SettingsList({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SettingsHeader(),
          ApiKeysSection(controller: controller),
          SearchSection(controller: controller),
          PrivacySection(controller: controller),
          const SummarizationSection(),
          SpeechSection(controller: controller),
          if (defaultTargetPlatform == TargetPlatform.android)
            const AssistantSection(),
          const ThemeSection(),
          const LanguageSection(),
          DisambiguationSection(controller: controller),
          const AboutSection(),
        ],
      ),
    );
  }
}
