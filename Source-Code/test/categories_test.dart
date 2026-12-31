import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkora/models/lesson.dart';
import 'package:talkora/providers/talkora_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Conversation categories', () {
    test('defines all six core conversation categories', () {
      expect(
        LessonCategory.values.map((c) => c.label).toList(),
        [
          'Daily Life',
          'Education',
          'Workplace',
          'Interviews',
          'Social Situations',
          'Public Speaking',
        ],
      );
    });

    test('every category has lessons, roleplays, drills, and daily topics', () async {
      final controller = TalkoraController();
      await controller.load();

      for (final category in LessonCategory.values) {
        expect(
          controller.lessonsInCategory(category),
          isNotEmpty,
          reason: '${category.label} should have at least one lesson',
        );
        expect(
          controller.scenariosInCategory(category),
          isNotEmpty,
          reason: '${category.label} should have at least one roleplay',
        );
        expect(
          controller.drillsInCategory(category),
          isNotEmpty,
          reason: '${category.label} should have at least one drill',
        );
        expect(
          controller.dailyTopicsInCategory(category),
          isNotEmpty,
          reason: '${category.label} should have at least one daily topic',
        );
      }

      controller.dispose();
    });

    test('categoryMastery increases when completing a lesson in that category', () async {
      final controller = TalkoraController();
      await controller.load();

      const category = LessonCategory.education;
      expect(controller.categoryMastery(category), 0);

      final lesson = controller.lessonsInCategory(category).first;
      await controller.completeLesson(lesson);

      expect(controller.categoryMastery(category), greaterThan(0));
      expect(controller.categoryMastery(LessonCategory.interviews), 0);

      controller.dispose();
    });
  });
}
