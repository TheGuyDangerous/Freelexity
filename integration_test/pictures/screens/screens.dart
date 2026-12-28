import 'package:freelexity/widgets/home/home_tabs.dart';

import '../stage.dart';
import 'alerts.dart';
import 'answer_settings.dart';
import 'library.dart';
import 'menus.dart';
import 'model_sheets.dart';
import 'parts.dart';
import 'search.dart';
import 'settings.dart';
import 'tabs.dart';
import 'thread.dart';
import 'thread_live.dart';

final Map<String, Future<void> Function(Stage)> screens = {
  'search': (stage) => stage.picture('search'),
  'photo_menu': showPhotoMenu,
  'typed': showTypedQuestion,
  'search_boxes': showSearchBoxes,
  'library': (stage) async {
    await stage.showTab(HomeTabs.library);
    await stage.picture('library');
  },
  'library_controls': showLibraryControls,
  'library_rows': showLibraryRows,
  'library_delete': showLibraryDelete,
  'library_empty': showEmptyLibrary,
  'settings': showSettings,
  'settings_touched': showSettingsTouched,
  'settings_page': showSettingsPage,
  'answer_settings': showAnswerSettings,
  'models': showModels,
  'assistant_settings': showAssistantSettings,
  'about': showAbout,
  'accent_colors': showAccentColors,
  'languages': showLanguages,
  'voices': showVoices,
  'server_models': showServerModels,
  'info': showInfo,
  'model_alerts': showModelAlerts,
  'tabs': showTouchedTabs,
  'tab_ends': showTabEnds,
  'tabs_covered': showTabsCovered,
  'keyboard': showKeyboard,
  'thread': showThread,
  'writing': showWrittenAnswer,
  'follow_up': showFollowUp,
  'failed': showFailedAnswer,
  'model_sheet': showModelSheet,
  'source': showSource,
  'image': showImage,
  'page_change': showPageChange,
  'parts': showParts,
  'parts_menu': showPartsMenu,
  'parts_touched': showTouchedParts,
  'parts_covered': showCoveredParts,
};
