import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('iOS knows every part that Dart asks for', () {
    final asked = {
      for (final file in Directory('lib/widgets/common/glass').listSync())
        ...RegExp("type: '(\\w+)'")
            .allMatches((file as File).readAsStringSync())
            .map((match) => match[1]),
    };
    final known = RegExp('"(\\w+)": ')
        .allMatches(
          File('ios/Runner/Glass/GlassParts.swift').readAsStringSync(),
        )
        .map((match) => match[1])
        .toSet();
    expect(asked, isNotEmpty);
    expect(known, asked);
  });
}
