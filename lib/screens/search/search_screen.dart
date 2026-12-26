import 'package:material_ui/material_ui.dart';

import 'search_screen_state.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.isShown = true});

  /// Whether the user sees this screen. It stays alive behind other tabs.
  final bool isShown;

  @override
  SearchScreenState createState() => SearchScreenState();
}
