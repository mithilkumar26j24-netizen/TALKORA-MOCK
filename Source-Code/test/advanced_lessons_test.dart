import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkora/models/lesson.dart';
import 'package:talkora/providers/talkora_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Advanced lessons', () {
    test('covers professional communication, presentations, debates, and group discussions', () async {
      final controller = TalkoraController();
      await controller.load();

      final essentials = controller.advancedEssentials;
      expect(essentials.length, 4);
      expect(
        essentials.map((l) => l.id).toList(),
        [
          'advanced_professional_communication',
          'advanced_presentations',
          'advanced_debates',
          'advanced_group_discussions',
        ],
      );
      expect(
        essentials.every((l) => l.difficulty == LessonDifficulty.advanced),
        isTrue,
      );
      expect(controller.advancedLessons.length, greaterThanOrEqualTo(4));

      controller.dispose();
    });

    test('each advanced lesson has structured steps, comparison, phrases, and quiz', () async {
      final controller = TalkoraController();
      await controller.load();

      for (final lesson in controller.advancedEssentials) {
        expect(lesson.steps.length, greaterThanOrEqualTo(2));
        expect(
          lesson.steps.any((step) => step.comparison != null),
          isTrue,
          reason: '${lesson.id} should include a phrasing comparison',
        );
        expect(
          lesson.steps.any((step) => step.keyPhrases.isNotEmpty),
          isTrue,
          reason: '${lesson.id} should include key phrases',
        );
        expect(lesson.checkQuestion.options.length, greaterThanOrEqualTo(3));
      }

      controller.dispose();
    });

    test('search finds all four advanced lessons', () async {
      final controller = TalkoraController();
      await controller.load();

      expect(
        controller.searchContent('professional communication').lessons.map((l) => l.id),
        contains('advanced_professional_communication'),
      );
      expect(
        controller.searchContent('presentations').lessons.map((l) => l.id),
        contains('advanced_presentations'),
      );
      expect(
        controller.searchContent('debates').lessons.map((l) => l.id),
        contains('advanced_debates'),
      );
      expect(
        controller.searchContent('group discussions').lessons.map((l) => l.id),
        contains('advanced_group_discussions'),
      );

      controller.dispose();
    });
  });
}
