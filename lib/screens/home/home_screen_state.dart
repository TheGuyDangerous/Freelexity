import 'package:material_ui/material_ui.dart';

import '../../utils/liquid_glass.dart';
import '../../widgets/assistant/assistant_answer_receiver.dart';
import '../../widgets/home/home_navigation_bar.dart';
import '../../widgets/home/home_tabs.dart';
import '../../widgets/home/warm_start.dart';
import '../../widgets/quick_actions/quick_action_host.dart';
import '../../widgets/search/check/google_check_host.dart';
import 'home_screen.dart';

class HomeScreenState extends State<HomeScreen> {
  int _currentIndex = HomeTabs.search;
  bool _settingsOpened = false;

  void setCurrentIndex(int index) {
    if (index < HomeTabs.search || index > HomeTabs.settings) return;
    setState(() {
      _currentIndex = index;
      if (index == HomeTabs.settings) _settingsOpened = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AssistantAnswerReceiver(
      child: GoogleCheckHost(
        child: QuickActionHost(
          onAction: (_) => setCurrentIndex(HomeTabs.search),
          child: Scaffold(
            extendBody: LiquidGlass.isAvailable,
            body: WarmStart(
              child: HomeTabs(
                currentIndex: _currentIndex,
                settingsOpened: _settingsOpened,
              ),
            ),
            bottomNavigationBar: HomeNavigationBar(
              currentIndex: _currentIndex,
              onTabSelected: setCurrentIndex,
            ),
          ),
        ),
      ),
    );
  }
}
