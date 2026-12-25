@TestOn('mac-os')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Runs the real script on a made-up Runner.app, so no iOS build is needed.
void main() {
  late Directory temp;
  late Directory app;
  late File ipa;

  void writeApp({
    String id = 'com.sannidhya.freelexity',
    String version = '1.2.3',
    String iconName = 'AppIcon',
  }) {
    File('${app.path}/Info.plist').writeAsStringSync('''
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>$id</string>
<key>CFBundleShortVersionString</key><string>$version</string>
<key>CFBundleVersion</key><string>7</string>
<key>MinimumOSVersion</key><string>15.0</string>
<key>CFBundleIcons</key><dict><key>CFBundlePrimaryIcon</key><dict>
<key>CFBundleIconName</key><string>$iconName</string>
</dict></dict>
</dict></plist>
''');
    File('${app.path}/Assets.car').writeAsStringSync('icons');
  }

  ProcessResult package(String version) => Process.runSync(
        'tool/package_ipa.sh',
        [version, ipa.path],
        environment: {'APP_PATH': app.path},
      );

  setUp(() {
    temp = Directory.systemTemp.createTempSync('package_ipa_test');
    app = Directory('${temp.path}/Runner.app')..createSync();
    ipa = File('${temp.path}/dist/app.ipa');
  });

  tearDown(() => temp.deleteSync(recursive: true));

  test('puts the app into the Payload folder of the IPA', () {
    writeApp();

    final result = package('1.2.3');

    expect(result.exitCode, 0, reason: '${result.stderr}');
    expect(result.stdout, contains('com.sannidhya.freelexity 1.2.3+7'));
    final files = Process.runSync('zipinfo', ['-1', ipa.path]).stdout as String;
    expect(
      files.trim().split('\n'),
      containsAll([
        'Payload/Runner.app/Info.plist',
        'Payload/Runner.app/Assets.car',
      ]),
    );
  });

  void expectRefused(String version, String message) {
    final result = package(version);
    expect(result.exitCode, isNot(0));
    expect(result.stderr, contains(message));
    expect(ipa.existsSync(), isFalse);
  }

  test('refuses an app with another version', () {
    writeApp(version: '1.2.2');
    expectRefused('1.2.3', 'CFBundleShortVersionString is 1.2.2');
  });

  test('refuses an app with another bundle id', () {
    writeApp(id: 'com.example.app');
    expectRefused('1.2.3', 'CFBundleIdentifier is com.example.app');
  });

  test('refuses an app without an icon', () {
    writeApp();
    File('${app.path}/Assets.car').deleteSync();
    expectRefused('1.2.3', 'no icon');
  });

  test('refuses an app that holds a provisioning profile', () {
    writeApp();
    File('${app.path}/embedded.mobileprovision').writeAsStringSync('profile');
    expectRefused('1.2.3', 'provisioning profile');
  });
}
