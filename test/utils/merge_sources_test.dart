import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/utils/merge_sources.dart';

void main() {
  final shown = [
    {'url': 'a', 'title': 'A', 'picture': null},
    {'url': 'b', 'title': 'B'},
  ];

  test('a picture that comes later joins its source', () {
    final merged = mergeSources(shown, [
      {'url': 'c', 'title': 'C'},
      {'url': 'a', 'title': '', 'picture': 'a.jpg'},
    ], mayGrow: false);

    expect(merged, [
      {'url': 'a', 'title': 'A', 'picture': 'a.jpg'},
      {'url': 'b', 'title': 'B'},
    ]);
  });

  test('new sources are added while the search is running', () {
    final merged = mergeSources(shown, [
      ...shown,
      {'url': 'c'},
    ], mayGrow: true);

    expect(merged.map((source) => source['url']), ['a', 'b', 'c']);
  });

  test('a source keeps its place when its link was renewed', () {
    final merged = mergeSources(
      [
        {'url': 'goto?1', 'title': 'A', 'description': 'About a.'},
        {'url': 'goto?2', 'title': 'B', 'description': 'About b.'},
      ],
      [
        {'url': 'goto?3', 'title': 'B', 'description': 'About b.', 'icon': 'b'},
      ],
      mayGrow: false,
    );

    expect(merged.map((source) => source['url']), ['goto?1', 'goto?3']);
    expect(merged.last['icon'], 'b');
  });
}
