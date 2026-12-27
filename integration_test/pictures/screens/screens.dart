import 'package:freelexity/widgets/home/home_tabs.dart';

import '../stage.dart';
import 'parts.dart';
import 'tabs.dart';
import 'thread.dart';

final Map<String, Future<void> Function(Stage)> screens = {
  'search': (stage) => stage.picture('search'),
  'library': (stage) async {
    await stage.showTab(HomeTabs.library);
    await stage.picture('library');
  },
  'settings': (stage) async {
    await stage.showTab(HomeTabs.settings);
    await stage.picture('settings');
  },
  'tabs': showTouchedTabs,
  'tab_ends': showTabEnds,
  'settings_changed': showSaveBar,
  'tabs_covered': showTabsCovered,
  'keyboard': showKeyboard,
  'thread': showThread,
  'source': showSource,
  'image': showImage,
  'page_change': showPageChange,
  'parts': showParts,
  'parts_menu': showPartsMenu,
  'parts_touched': showTouchedParts,
  'parts_covered': showCoveredParts,
};
