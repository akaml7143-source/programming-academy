import 'package:flutter_test/flutter_test.dart';
import 'package:programming_academy/data/academy_curriculum_extension.dart';

void main() {
  test('The eight learning paths expose 24 unique bilingual lessons', () {
    expect(academyCurriculum, hasLength(8));
    final lessons = academyCurriculum.expand((course) => course.lessons).toList();
    expect(lessons, hasLength(24));
    expect(lessons.map((lesson) => lesson.id).toSet(), hasLength(24));
    expect(
      lessons.map((lesson) => lesson.id),
      containsAll(<String>[
        'foundations-03',
        'python-06',
        'dart-03',
        'flutter-02',
        'web-03',
        'data-02',
        'ai-02',
        'engineering-02',
      ]),
    );
    for (final lesson in lessons) {
      expect(lesson.explanations, isNotEmpty, reason: lesson.id);
      expect(lesson.codeLines, isNotEmpty, reason: lesson.id);
      expect(lesson.options, hasLength(3), reason: lesson.id);
      expect(lesson.correctIndex, inInclusiveRange(0, 2), reason: lesson.id);
    }
  });
}
