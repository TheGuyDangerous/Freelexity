import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xml/xml.dart';

/// The top level keys of a property list with their raw value elements.
Map<String, XmlElement> readPlist(String path) {
  final dict = XmlDocument.parse(File(path).readAsStringSync()).rootElement
      .getElement('dict')!;
  final children = dict.childElements.toList();
  return {
    for (var i = 0; i < children.length; i += 2)
      children[i].innerText: children[i + 1],
  };
}

void main() {
  final plist = readPlist('ios/Runner/Info.plist');

  // iOS shows these when it asks for permission, and kills an app that uses the
  // microphone, speech recognition or camera without one.
  const usageDescriptions = {
    'NSMicrophoneUsageDescription': 'voice search (record, speech_to_text)',
    'NSSpeechRecognitionUsageDescription': 'voice search (speech_to_text)',
    'NSCameraUsageDescription': 'photo search (image_picker)',
    'NSPhotoLibraryUsageDescription': 'photo search (image_picker)',
    'NSLocalNetworkUsageDescription': 'summaries from a local AI server',
  };

  for (final MapEntry(:key, value: usedBy) in usageDescriptions.entries) {
    test('$key explains $usedBy', () {
      expect(plist, contains(key));
      expect(plist[key]!.innerText, startsWith('Freelexity '));
    });
  }

  test('shows the app name on the home screen', () {
    expect(plist['CFBundleDisplayName']!.innerText, 'Freelexity');
  });

  test('takes the version from pubspec.yaml or --build-name', () {
    expect(
      plist['CFBundleShortVersionString']!.innerText,
      r'$(FLUTTER_BUILD_NAME)',
    );
    expect(plist['CFBundleVersion']!.innerText, r'$(FLUTTER_BUILD_NUMBER)');
  });

  test('declares that it only uses exempt encryption (HTTPS)', () {
    expect(plist['ITSAppUsesNonExemptEncryption']!.name.local, 'false');
  });
}
