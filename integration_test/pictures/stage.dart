import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/home/home_screen.dart';
import 'package:freelexity/screens/home/home_screen_state.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:material_ui/material_ui.dart';

import 'picture_desk.dart';

class Stage {
  static const Duration _calm = Duration(milliseconds: 1200);

  final PictureDesk desk = PictureDesk();
  final LiveWidgetController tester = LiveWidgetController(
    WidgetsBinding.instance,
  );
  String look = '';

  HomeScreenState get _home =>
      tester.state(find.byType(HomeScreen, skipOffstage: false));

  NavigatorState get navigator => Navigator.of(_home.context);

  Future<void> waitForHome() async {
    do {
      await rest();
    } while (find.byType(HomeScreen).evaluate().isEmpty);
  }

  Future<void> setLook(String name, {bool isDark = true, String? text}) async {
    look = name;
    final theme = ThemeProvider.of(_home.context);
    if (theme.isDarkMode != isDark) theme.toggleTheme();
    await desk.ask('text-size', [text ?? 'large']);
    await rest();
  }

  Future<void> rest([Duration duration = _calm]) =>
      Future<void>.delayed(duration);

  Future<void> picture(String name) => desk.ask('picture', ['${name}_$look']);

  Future<void> showTab(int index) async {
    _home.setCurrentIndex(index);
    await rest();
  }

  Future<void> open(Widget screen) async {
    push(screen);
    await rest();
  }

  void push(Widget screen) =>
      navigator.push(MaterialPageRoute<void>(builder: (_) => screen));

  Future<void> tap(Finder finder) async {
    await tester.tap(finder);
    await rest();
  }

  Future<void> touch(String kind, Offset at, [List<Object> more = const []]) =>
      desk.ask('touch', [kind, at.dx, at.dy, ...more]);

  Future<void> answer(int button) => desk.ask('touch', ['answer', button]);

  Future<void> backHome() async {
    navigator.popUntil((route) => route.isFirst);
    await showTab(0);
  }
}
