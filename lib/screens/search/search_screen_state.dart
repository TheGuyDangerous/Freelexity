import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/custom_page_route.dart';
import '../../l10n/l10n.dart';
import '../../services/llm/summarizer.dart';
import '../../services/photo/picked_image.dart';
import '../../services/quick_actions/quick_action_router.dart';
import '../../utils/audio_helpers.dart';
import '../../utils/constants.dart';
import '../../utils/share_helper.dart';
import '../../widgets/common/keyboard_dismisser.dart';
import '../../widgets/quick_actions/quick_action_host.dart';
import '../../widgets/quick_actions/quick_action_listener.dart';
import '../../widgets/search/search_app_bar.dart';
import '../../widgets/search/search_input.dart';
import '../../widgets/search/search_layout.dart';
import '../thread/thread_loading_screen.dart';
import 'search_screen.dart';
import 'voice/voice_search.dart';

class SearchScreenState extends State<SearchScreen> with VoiceSearch {
  final FocusNode _searchFocusNode = FocusNode();
  final FlutterTts _flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    initializeTts(_flutterTts);
    _searchFocusNode.addListener(_warmUpModel);
  }

  void _warmUpModel() {
    if (_searchFocusNode.hasFocus) Summarizer().warmUp();
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  void performSearch() {
    final query = searchController.text;
    if (query.trim().isEmpty) return;

    voice.cancel();
    dismissKeyboard();
    Navigator.of(context)
        .push(fadePageRoute(context, ThreadLoadingScreen(query: query)));
  }

  void _searchFor(String query) {
    searchController.text = query;
    performSearch();
  }

  void _searchWithPhoto(ImagePickSource source) {
    voice.cancel();
    dismissKeyboard();
    QuickActionHost.maybeOf(context)?.dispatcher.dispatch(switch (source) {
      ImagePickSource.camera => QuickAction.camera,
      ImagePickSource.gallery => QuickAction.gallery,
    });
  }

  void _shareApp(Rect button) {
    final l10n = context.l10n;
    shareText(
      l10n.shareAppText(AppConstants.appName, AppConstants.githubUrl),
      origin: button,
      copiedMessage: l10n.shareLinkCopied,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: SearchAppBar(onSharePressed: _shareApp),
      body: SearchLayout(
        input: QuickActionListener(
          onFocusSearch: _searchFocusNode.requestFocus,
          onStartVoice: startVoice,
          onQuery: _searchFor,
          child: SearchInput(
            controller: searchController,
            focusNode: _searchFocusNode,
            voice: voice,
            onSearch: performSearch,
            onListenPressed: toggleListening,
            onPhotoSearch: _searchWithPhoto,
          ),
        ),
      ),
    );
  }
}
