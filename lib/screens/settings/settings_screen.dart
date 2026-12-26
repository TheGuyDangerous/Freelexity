import 'package:material_ui/material_ui.dart';

import '../../services/groq_api_service.dart';
import '../../services/search_service.dart';
import 'settings_screen_state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.searchService, this.groqApiService});

  /// Check the API keys on "Save & Validate"; only tests pass them.
  final SearchService? searchService;
  final GroqApiService? groqApiService;

  @override
  State<SettingsScreen> createState() => SettingsScreenState();
}
