import 'package:flutter_test/flutter_test.dart';
import 'package:programming_academy/data/academy_curriculum_extension.dart';
import 'package:programming_academy/screens/visual_library_screen.dart';

void main() {

  test('The searchable visual library contains 59 unique offline diagrams', () {
    expect(visualLibraryTopics, hasLength(59));
    expect(visualLibraryTopics.map((topic) => topic.id).toSet(), hasLength(59));
    for (final topic in visualLibraryTopics) {
      expect(topic.titleEn, isNotEmpty, reason: topic.id);
      expect(topic.titleAr, isNotEmpty, reason: topic.id);
      expect(topic.explanationEn, isNotEmpty, reason: topic.id);
      expect(topic.explanationAr, isNotEmpty, reason: topic.id);
      expect(topic.code, isNotEmpty, reason: topic.id);
      expect(topic.codeAr, isNotEmpty, reason: topic.id);
      if (topic.diagram == 'custom') {
        expect(topic.diagramSteps.length, greaterThanOrEqualTo(3), reason: topic.id);
      }
    }
  });

  test('The eight learning paths expose 64 unique bilingual lessons', () {
    expect(academyCurriculum, hasLength(8));
    final lessons = academyCurriculum.expand((course) => course.lessons).toList();
    expect(lessons, hasLength(64));
    expect(lessons.map((lesson) => lesson.id).toSet(), hasLength(64));
    expect(
      lessons.map((lesson) => lesson.id),
      containsAll(<String>[
        'foundations-03',
        'foundations-07',
        'python-06',
        'python-14',
        'dart-03',
        'dart-08',
        'flutter-02',
        'flutter-08',
        'web-03',
        'web-08',
        'data-02',
        'data-07',
        'ai-02',
        'ai-05',
        'engineering-02',
        'engineering-07',
      ]),
    );
    for (final course in academyCurriculum) {
      expect(course.titleEn, isNotEmpty);
      expect(course.titleAr, isNotEmpty);
      expect(course.description.en, isNotEmpty);
      expect(course.description.ar, isNotEmpty);
      for (final topic in course.topics) {
        expect(topic.en, isNotEmpty);
        expect(topic.ar, isNotEmpty);
      }
      for (final lesson in course.lessons) {
        expect(lesson.titleEn, isNotEmpty, reason: lesson.id);
        expect(lesson.titleAr, isNotEmpty, reason: lesson.id);
        expect(lesson.summary.en, isNotEmpty, reason: lesson.id);
        expect(lesson.summary.ar, isNotEmpty, reason: lesson.id);
        expect(lesson.explanations, isNotEmpty, reason: lesson.id);
        expect(lesson.codeLines, isNotEmpty, reason: lesson.id);
        expect(lesson.output, isNotEmpty, reason: lesson.id);
        expect(lesson.exercise.en, isNotEmpty, reason: lesson.id);
        expect(lesson.exercise.ar, isNotEmpty, reason: lesson.id);
        expect(lesson.question.en, isNotEmpty, reason: lesson.id);
        expect(lesson.question.ar, isNotEmpty, reason: lesson.id);
        expect(lesson.options, hasLength(3), reason: lesson.id);
        expect(lesson.options.every((option) => option.en.isNotEmpty && option.ar.isNotEmpty), isTrue, reason: lesson.id);
        expect(lesson.correctIndex, inInclusiveRange(0, 2), reason: lesson.id);
        expect(lesson.answerExplanation.en, isNotEmpty, reason: lesson.id);
        expect(lesson.answerExplanation.ar, isNotEmpty, reason: lesson.id);
        for (final explanation in lesson.explanations) {
          expect(explanation.en, isNotEmpty, reason: lesson.id);
          expect(explanation.ar, isNotEmpty, reason: lesson.id);
        }
        for (final code in lesson.codeLines) {
          expect(code.code, isNotEmpty, reason: lesson.id);
          expect(code.ar, isNotEmpty, reason: lesson.id);
        }
      }
    }
  });
}
