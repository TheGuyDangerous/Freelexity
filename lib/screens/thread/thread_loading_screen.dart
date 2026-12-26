import 'package:material_ui/material_ui.dart';

import '../../services/search/search_service.dart';
import 'thread_loading_screen_state.dart';

class ThreadLoadingScreen extends StatefulWidget {
  final String query;
  final String? savedThreadPath;
  final Map<String, dynamic>? savedThreadData;
  final SearchService? searchService;
  final Duration slowAfter;

  const ThreadLoadingScreen({
    super.key,
    required this.query,
    this.savedThreadPath,
    this.savedThreadData,
    this.searchService,
    this.slowAfter = const Duration(seconds: 12),
  });

  bool get isSearch => savedThreadPath == null && savedThreadData == null;

  @override
  State<ThreadLoadingScreen> createState() => ThreadLoadingScreenState();
}
