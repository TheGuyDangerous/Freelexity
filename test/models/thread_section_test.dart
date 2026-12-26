import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/thread_section.dart';

void main() {
  test('an answer that was still to come is saved as missing', () {
    final section = ThreadSection(query: 'jaguar', summary: '');
    expect(ThreadSection.fromJson(section.toJson()).failed, isTrue);
  });

  test('a written answer is saved with its question', () {
    final section = ThreadSection(query: 'jaguar', summary: 'A big cat.');
    final saved = ThreadSection.fromJson(section.toJson());
    expect(saved.summary, 'A big cat.');
    expect(saved.failed, isFalse);
  });
}
