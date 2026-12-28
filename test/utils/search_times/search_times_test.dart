import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/utils/search_times/search_step.dart';
import 'package:freelexity/utils/search_times/search_times.dart';

void main() {
  test('the normal app measures nothing', () {
    final times = SearchTimes()
      ..start()
      ..mark(SearchStep.word);

    expect(SearchTimes.isBuiltIn, isFalse);
    expect(times.questions, isEmpty);
  });

  test('keeps the first time of each step', () async {
    final times = SearchTimes(isOn: true)
      ..start()
      ..mark(SearchStep.word);
    final first = times.questions.first[SearchStep.word];
    await Future<void>.delayed(const Duration(milliseconds: 5));
    times.mark(SearchStep.word);

    expect(times.questions.first[SearchStep.word], first);
  });

  test('keeps the last three questions, the newest first', () {
    final times = SearchTimes(isOn: true);
    for (var i = 0; i < 5; i++) {
      times.start();
    }
    times.mark(SearchStep.page);

    expect(times.questions, hasLength(3));
    expect(times.questions.first.keys, [SearchStep.page]);
    expect(times.questions.last, isEmpty);
  });
}
