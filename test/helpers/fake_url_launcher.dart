import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class FakeUrlLauncher extends Fake
    with MockPlatformInterfaceMixin
    implements UrlLauncherPlatform {
  bool canLaunchResult = true;
  final checked = <String>[];
  final launched = <String>[];

  @override
  Future<bool> canLaunch(String url) async {
    checked.add(url);
    return canLaunchResult;
  }

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launched.add(url);
    return true;
  }
}

FakeUrlLauncher useFakeUrlLauncher() {
  final realLauncher = UrlLauncherPlatform.instance;
  final launcher = FakeUrlLauncher();
  UrlLauncherPlatform.instance = launcher;
  addTearDown(() => UrlLauncherPlatform.instance = realLauncher);
  return launcher;
}
