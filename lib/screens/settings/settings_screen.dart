import 'package:material_ui/material_ui.dart';

import '../../services/llm/groq/groq_api_service.dart';
import '../../services/search/search_service.dart';
import 'settings_screen_state.dart';

class SettingsScreen extends StatefulWidget {
  final SearchService? searchService;
  final GroqApiService? groqApiService;

  const SettingsScreen({super.key, this.searchService, this.groqApiService});

  @override
  State<SettingsScreen> createState() => SettingsScreenState();
}
