import 'package:material_ui/material_ui.dart';

import '../../services/search/search_service.dart';
import 'settings_screen_state.dart';

class SettingsScreen extends StatefulWidget {
  final SearchService? searchService;

  const SettingsScreen({super.key, this.searchService});

  @override
  State<SettingsScreen> createState() => SettingsScreenState();
}
