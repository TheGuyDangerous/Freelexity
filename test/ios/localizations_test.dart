// Checks that iOS knows the app's languages and shows its permission
// prompts in them.
//
// iOS reads the prompts from Info.plist, in English, and from
// <language>.lproj/InfoPlist.strings for other languages. It only uses a
// .strings file the Xcode project builds into the app.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:xml/xml.dart';

import 'info_plist_test.dart' show readPlist;

/// The `"key" = "value";` entries of a .strings file.
Map<String, String> _readStrings(String path) => {
      for (final match in RegExp(r'"(\w+)" = "((?:[^"\\]|\\.)*)";')
          .allMatches(File(path).readAsStringSync()))
        match.group(1)!: match.group(2)!,
    };

void main() {
  final plist = readPlist('ios/Runner/Info.plist');
  final project =
      File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync();
  final languages = [
    for (final locale in L10n.supportedLocales) locale.languageCode,
  ];
  final prompts = {
    for (final MapEntry(:key, :value) in plist.entries)
      if (key.endsWith('UsageDescription')) key: value.innerText,
  };

  test('declares every language the app has', () {
    expect(
      plist['CFBundleLocalizations']!
          .findElements('string')
          .map((element) => element.innerText),
      languages,
    );
  });

  test('has permission prompts to translate', () {
    expect(prompts, hasLength(greaterThanOrEqualTo(5)));
  });

  for (final language in languages.where((code) => code != 'en')) {
    group('$language.lproj/InfoPlist.strings', () {
      final path = 'ios/Runner/$language.lproj/InfoPlist.strings';

      test('translates every permission prompt', () {
        final translated = _readStrings(path);

        expect(translated.keys.toSet(), prompts.keys.toSet());
        for (final MapEntry(:key, :value) in translated.entries) {
          expect(value, isNot(prompts[key]), reason: key);
          expect(value, startsWith('Freelexity '), reason: key);
        }
      });

      test('is built into the app', () {
        expect(project, contains('path = $language.lproj/InfoPlist.strings;'));
        expect(
            RegExp(r'knownRegions = \(([^)]*)\)').firstMatch(project)!.group(1),
            contains('$language,'));
      });
    });
  }

  test('copies the translations into the app bundle', () {
    // The Runner target's resources are the ones with the storyboards.
    final phases =
        RegExp(r'isa = PBXResourcesBuildPhase;[^}]*?files = \(([^)]*)\)')
            .allMatches(project)
            .map((match) => match.group(1)!);
    final runner =
        phases.singleWhere((files) => files.contains('Main.storyboard'));
    expect(runner, contains('InfoPlist.strings in Resources'));
  });
}
