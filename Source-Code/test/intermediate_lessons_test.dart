import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkora/models/lesson.dart';
import 'package:talkora/providers/talkora_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Intermediate lessons', () {
    test('covers expressing opinions, maintaining conversations, storytelling, and discussing topics', () async {
      final controller = TalkoraController();
      await controller.load();

      final essentials = controller.intermediateEssentials;
      expect(essentials.length, 4);
      expect(
        essentials.map((l) => l.id).toList(),
        [
          'intermediate_expressing_opinions',
          'intermediate_maintaining_conversations',
          'intermediate_storytelling',
          'intermediate_discussing_topics',
        ],
      );
      expect(
        essentials.every((l) => l.difficulty == LessonDifficulty.intermediate),
        isTrue,
      );
      expect(controller.intermediateLessons.length, greaterThanOrEqualTo(4));

      controller.dispose();
    });

    test('each intermediate builder has structured steps, comparison, phrases, and quiz', () async {
      final controller = TalkoraController();
      await controller.load();

      for (final lesson in controller.intermediateEssentials) {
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

    test('search finds all four intermediate lessons', () async {
      final controller = TalkoraController();
      await controller.load();

      expect(
        controller.searchContent('opinions').lessons.map((l) => l.id),
        contains('intermediate_expressing_opinions'),
      );
      expect(
        controller.searchContent('maintaining conversations').lessons.map((l) => l.id),
        contains('intermediate_maintaining_conversations'),
      );
      expect(
        controller.searchContent('storytelling').lessons.map((l) => l.id),
        contains('intermediate_storytelling'),
      );
      expect(
        controller.searchContent('different topics').lessons.map((l) => l.id),
        contains('intermediate_discussing_topics'),
      );

      controller.dispose();
    });
  });
}
