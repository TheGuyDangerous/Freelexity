import 'package:flutter_test/flutter_test.dart';

import '../../tool/structure/structure_problems.dart';

const _widget = 'class Tile extends StatelessWidget {}';

String _build(int lines) =>
    'class A {\n  Widget build(BuildContext context) {\n'
    '${'    pad();\n' * (lines - 2)}  }\n}\n';

void main() {
  test('a file may have 100 lines', () {
    expect(structureProblems('test/a.dart', 'a();\n' * 100), isEmpty);
    expect(structureProblems('test/a.dart', 'a();\n' * 101), ['101 lines']);
  });

  test('a build method may have 50 lines', () {
    expect(structureProblems('lib/a.dart', _build(50)), isEmpty);
    expect(structureProblems('lib/a.dart', _build(51)), [
      'build method of 51 lines',
    ]);
  });

  test('a file in lib has one widget and no methods that return one', () {
    expect(structureProblems('lib/a.dart', _widget), isEmpty);
    expect(structureProblems('lib/a.dart', '$_widget\n$_widget'), [
      '2 widgets: Tile, Tile',
    ]);
    expect(structureProblems('lib/a.dart', '  Widget _header() => a;'), [
      'method _header() returns a widget',
    ]);
    expect(structureProblems('test/a.dart', '$_widget\n$_widget'), isEmpty);
  });

  test('comments and part files are not allowed, directives are', () {
    expect(structureProblems('lib/a.dart', '// why\n/* how */'), [
      '2 comments',
    ]);
    expect(structureProblems('lib/a.dart', "part 'b.dart';"), [
      'uses part files',
    ]);
    expect(
      structureProblems('lib/a.dart', "// ignore: a\nfinal b = 'http://c';"),
      isEmpty,
    );
  });
}
