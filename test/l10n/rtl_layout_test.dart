import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../helpers/l10n/non_directional_layout.dart';

void main() {
  test('finds layout code that ignores the text direction', () {
    expect(
      nonDirectionalLayout('EdgeInsets.only(left: 4, bottom: 16)'),
      hasLength(1),
    );
    expect(
      nonDirectionalLayout('EdgeInsets.only(\n  right: 8,\n)'),
      hasLength(1),
    );
    expect(
      nonDirectionalLayout('EdgeInsets.fromLTRB(1, 2, 3, 4)'),
      hasLength(1),
    );
    expect(
      nonDirectionalLayout('alignment: Alignment.centerRight'),
      hasLength(1),
    );
    expect(
      nonDirectionalLayout('Positioned(right: 30, child: x)'),
      hasLength(1),
    );
    expect(
      nonDirectionalLayout('EdgeInsets.only(top: 4, bottom: 16)'),
      isEmpty,
    );
    expect(
      nonDirectionalLayout('EdgeInsetsDirectional.only(start: 4)'),
      isEmpty,
    );
    expect(nonDirectionalLayout('Alignment.center'), isEmpty);
    expect(
      nonDirectionalLayout('Positioned(left: 0, right: 0, bottom: 4,'),
      isEmpty,
    );
  });

  test('lib/ uses directional paddings, alignments and offsets', () {
    final found = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      if (file.path.contains('app_localizations')) continue;
      for (final hit in nonDirectionalLayout(file.readAsStringSync())) {
        found.add('${file.path}:$hit');
      }
    }

    expect(
      found,
      isEmpty,
      reason:
          'Use EdgeInsetsDirectional, AlignmentDirectional and '
          'PositionedDirectional so the layout mirrors in RTL languages.',
    );
  });
}
