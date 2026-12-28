import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/theme/readable_accent.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  double contrast(Color a, Color b) {
    final lights = [a.computeLuminance(), b.computeLuminance()]..sort();
    return (lights.last + 0.05) / (lights.first + 0.05);
  }

  const dark = Color(0xFF111318);

  test('keeps a colour that can be read', () {
    expect(readableAccent(Colors.blue, dark).toARGB32(), 0xFF2196F3);
    expect(readableAccent(Colors.blue, Colors.white).toARGB32(), 0xFF2196F3);
  });

  test('text on a colour is white, on a pale one black', () {
    expect(textOn(Colors.blue), Colors.white);
    expect(textOn(Colors.amber), Colors.black);
  });

  for (final color in Colors.primaries) {
    test('$color can be read on dark and on light', () {
      for (final background in [dark, Colors.white]) {
        final accent = readableAccent(color, background);
        expect(contrast(accent, background), greaterThanOrEqualTo(3));
      }
    });
  }
}
