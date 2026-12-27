import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_stage.dart';
import 'package:freelexity/models/thread_part.dart';
import 'package:freelexity/models/thread_section.dart';

void main() {
  test('an answer saved while it is being written can be asked again', () {
    final section = ThreadSection(query: 'jaguar')..start();
    section.showStage(SearchStage.summarizing);
    section.summary = 'Jaguars are';

    final saved = ThreadSection.fromJson(section.toJson());
    expect(saved.summary, isNull);
    expect(saved.failed, contains(ThreadPart.sources));

    section.loading.remove(ThreadPart.answer);
    expect(ThreadSection.fromJson(section.toJson()).summary, 'Jaguars are');
  });
}
