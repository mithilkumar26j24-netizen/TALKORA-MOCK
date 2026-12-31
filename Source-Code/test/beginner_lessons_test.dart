import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkora/models/lesson.dart';
import 'package:talkora/providers/talkora_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Beginner lessons', () {
    test('covers greetings, self-introduction, asking questions, and everyday conversation', () async {
      final controller = TalkoraController();
      await controller.load();

      final essentials = controller.beginnerEssentials;
      expect(essentials.length, 4);
      expect(
        essentials.map((l) => l.id).toList(),
        [
          'beginner_greetings',
          'beginner_self_intro',
          'beginner_asking_questions',
          'beginner_everyday_conversation',
        ],
      );
      expect(
        essentials.every((l) => l.difficulty == LessonDifficulty.beginner),
        isTrue,
      );
      expect(controller.beginnerLessons.length, greaterThanOrEqualTo(4));

      controller.dispose();
    });

    test('each beginner essential has structured steps, comparison, phrases, and quiz', () async {
      final controller = TalkoraController();
      await controller.load();

      for (final lesson in controller.beginnerEssentials) {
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

    test('search finds all four beginner starter topics', () async {
      final controller = TalkoraController();
      await controller.load();

      expect(
        controller.searchContent('greetings').lessons.map((l) => l.id),
        contains('beginner_greetings'),
      );
      expect(
        controller.searchContent('self-introduction').lessons.map((l) => l.id),
        contains('beginner_self_intro'),
      );
      expect(
        controller.searchContent('yes/no').lessons.map((l) => l.id),
        contains('beginner_asking_questions'),
      );
      expect(
        controller.searchContent('everyday conversation').lessons.map((l) => l.id),
        contains('beginner_everyday_conversation'),
      );

      controller.dispose();
    });
  });
}
