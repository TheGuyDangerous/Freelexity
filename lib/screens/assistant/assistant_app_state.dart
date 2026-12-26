import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_strings_sync.dart';
import '../../l10n/l10n.dart';
import '../../l10n/locale_provider.dart';
import '../../models/voice_answer.dart';
import '../../services/voice_assistant/assistant_launch.dart';
import '../../theme/theme_provider.dart';
import '../../utils/constants.dart';
import 'assistant_app.dart';
import 'assistant_screen.dart';

class AssistantAppState extends State<AssistantApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    widget.bridge.setRelaunchHandler(_relaunch);
  }

  @override
  void dispose() {
    widget.bridge.setRelaunchHandler(null);
    widget.controller.dispose();
    super.dispose();
  }

  Future<void> _relaunch(AssistantLaunch launch) async {
    _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    await widget.controller.cancel();
    if (_listensOnOpen(launch)) await widget.controller.startListening();
  }

  bool _listensOnOpen(AssistantLaunch launch) =>
      launch.autoListen && widget.settings.listenOnOpen;

  Future<void> _openAnswer(VoiceAnswer answer) async {
    await widget.handoff.save(answer);
    if (await widget.bridge.tryOpenApp()) return;
    await widget.handoff.clear();
    await _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (context) => widget.threadBuilder(answer),
      ),
    );
  }

  Future<void> _askInApp(String question) async {
    await widget.questionHandoff.save(question);
    await widget.bridge.openApp();
  }

  Route<void> _assistantRoute(RouteSettings settings) => MaterialPageRoute(
    settings: settings,
    builder: (context) => AssistantScreen(
      controller: widget.controller,
      autoListen: _listensOnOpen(widget.launch),
      settings: widget.settings,
      onDismiss: widget.bridge.finish,
      onOpenAnswer: _openAnswer,
      onOpenSource: (source) => widget.openUrl(source.url),
      onOpenPermissionSettings: widget.bridge.openAppSettings,
      onOpenApp: widget.bridge.openApp,
      onAskInApp: _askInApp,
      onPositionChanged: widget.settingsStore.savePosition,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, LocaleProvider>(
      builder: (context, themeProvider, localeProvider, _) => MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        navigatorKey: _navigatorKey,
        theme: themeProvider.theme,
        locale: localeProvider.locale,
        localizationsDelegates: L10n.delegates,
        supportedLocales: L10n.supportedLocales,
        builder: (context, child) => AppStringsSync(child: child!),
        onGenerateInitialRoutes: (_) => [
          _assistantRoute(
            const RouteSettings(name: Navigator.defaultRouteName),
          ),
        ],
        onGenerateRoute: (settings) =>
            settings.name == Navigator.defaultRouteName
            ? _assistantRoute(settings)
            : null,
      ),
    );
  }
}
