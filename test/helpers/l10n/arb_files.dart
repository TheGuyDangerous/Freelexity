import 'dart:convert';
import 'dart:io';

const arbDir = 'lib/l10n';
const templateLocale = 'en';

Map<String, dynamic> readArb(String locale) =>
    jsonDecode(File('$arbDir/app_$locale.arb').readAsStringSync())
        as Map<String, dynamic>;

Map<String, String> messagesOf(Map<String, dynamic> arb) => {
  for (final entry in arb.entries)
    if (!entry.key.startsWith('@')) entry.key: entry.value as String,
};

final arbLocales =
    Directory(arbDir)
        .listSync()
        .map(
          (file) => RegExp(r'app_(\w+)\.arb$').firstMatch(file.path)?.group(1),
        )
        .whereType<String>()
        .toList()
      ..sort();
