import 'package:material_ui/material_ui.dart';

import '../../services/search/search_service.dart';
import 'thread_loading_screen_state.dart';

class ThreadLoadingScreen extends StatefulWidget {
  final String query;
  final SearchService? searchService;
  final Duration slowAfter;

  const ThreadLoadingScreen({
    super.key,
    required this.query,
    this.searchService,
    this.slowAfter = const Duration(seconds: 12),
  });

  @override
  State<ThreadLoadingScreen> createState() => ThreadLoadingScreenState();
}
