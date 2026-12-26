import 'dart:io';

import 'structure/structure_problems.dart';

final RegExp _generated = RegExp(
  r'(\.g|\.freezed|\.mocks)\.dart$|app_localizations\w*\.dart$|generated_plugin_registrant\.dart$',
);

void main() {
  final listed = Process.runSync('git', ['ls-files', '*.dart']);
  final files = '${listed.stdout}'
      .split('\n')
      .where((name) => name.isNotEmpty && !_generated.hasMatch(name))
      .where((name) => File(name).existsSync())
      .toList();
  var broken = 0;
  for (final name in files) {
    final found = structureProblems(name, File(name).readAsStringSync());
    if (found.isEmpty) continue;
    broken++;
    stdout.writeln('$name: ${found.join('; ')}');
  }
  stdout.writeln(
    broken == 0
        ? 'OK, ${files.length} files'
        : '$broken of ${files.length} files break the rules',
  );
  exitCode = broken == 0 && files.isNotEmpty ? 0 : 1;
}
