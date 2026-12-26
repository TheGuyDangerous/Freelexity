import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/search/grid_background.dart';

/// A canvas that only records the lines drawn on it.
class LineRecordingCanvas extends Fake implements Canvas {
  final lines = <(Offset, Offset, Paint)>[];

  @override
  void drawLine(Offset p1, Offset p2, Paint paint) =>
      lines.add((p1, p2, paint));
}

void main() {
  group('GridBackgroundPainter', () {
    test('draws vertical, horizontal and diagonal lines every grid step', () {
      final canvas = LineRecordingCanvas();

      GridBackgroundPainter(color: Colors.white)
          .paint(canvas, const Size(100, 60));

      final ends = canvas.lines.map((line) => (line.$1, line.$2)).toList();
      // Vertical lines at x = 0, 30, 60, 90.
      expect(ends.sublist(0, 4), [
        for (final x in [0.0, 30.0, 60.0, 90.0]) (Offset(x, 0), Offset(x, 60)),
      ]);
      // Horizontal lines at y = 0, 30, 60.
      expect(ends.sublist(4, 7), [
        for (final y in [0.0, 30.0, 60.0]) (Offset(0, y), Offset(100, y)),
      ]);
      // Two diagonals for each offset from 0 to 150 (up to width + height).
      expect(ends.sublist(7), hasLength(12));
      expect(ends[7], (Offset.zero, Offset.zero));
      expect(ends[8], (const Offset(0, 60), const Offset(100, 0)));
      expect(ends.last, (const Offset(150, 60), const Offset(100, 150)));
    });

    test('uses the grid size, stroke width and a faded color', () {
      final canvas = LineRecordingCanvas();

      GridBackgroundPainter(
        color: const Color(0xFF336699),
        opacity: 0.5,
        gridSize: 50,
        strokeWidth: 2,
      ).paint(canvas, const Size(100, 100));

      // 3 vertical + 3 horizontal + 2 x 5 diagonals.
      expect(canvas.lines, hasLength(16));
      final paint = canvas.lines.first.$3;
      expect(paint.strokeWidth, 2);
      expect(paint.style, PaintingStyle.stroke);
      expect(paint.color.a, closeTo(0.5, 0.01));
      expect(paint.color.r, closeTo(const Color(0xFF336699).r, 1e-6));
      expect(paint.color.b, closeTo(const Color(0xFF336699).b, 1e-6));
    });

    test('repaints only when a setting changes', () {
      final painter = GridBackgroundPainter(color: Colors.white);

      expect(
        painter.shouldRepaint(GridBackgroundPainter(color: Colors.white)),
        isFalse,
      );
      expect(
        painter.shouldRepaint(GridBackgroundPainter(color: Colors.black)),
        isTrue,
      );
      expect(
        painter.shouldRepaint(
          GridBackgroundPainter(color: Colors.white, opacity: 0.2),
        ),
        isTrue,
      );
      expect(
        painter.shouldRepaint(
          GridBackgroundPainter(color: Colors.white, gridSize: 10),
        ),
        isTrue,
      );
      expect(
        painter.shouldRepaint(
          GridBackgroundPainter(color: Colors.white, strokeWidth: 1),
        ),
        isTrue,
      );
    });
  });
}
