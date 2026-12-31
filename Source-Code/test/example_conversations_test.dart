import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkora/data/example_conversations_data.dart';
import 'package:talkora/providers/talkora_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Example conversations coverage', () {
    test('every lesson has a realistic two-person conversation with explanations and phrases', () async {
      final controller = TalkoraController();
      await controller.load();

      expect(controller.lessons.length, 24);
      expect(kExampleConversations.length, greaterThanOrEqualTo(24));

      for (final lesson in controller.lessons) {
        final example = controller.exampleConversationForLesson(lesson.id);
        expect(
          example,
          isNotNull,
          reason: 'Missing example conversation for ${lesson.id}',
        );
        expect(example!.setting.trim(), isNotEmpty);
        expect(example.lines.length, greaterThanOrEqualTo(4));

        final speakers = example.lines.map((line) => line.speaker).toSet();
        expect(
          speakers.length,
          2,
          reason: '${lesson.id} should feature two distinct speakers',
        );

        for (final line in example.lines) {
          expect(line.text.trim(), isNotEmpty);
          expect(line.explanation.trim(), isNotEmpty);
        }

        expect(
          example.usefulPhrases.length,
          greaterThanOrEqualTo(3),
          reason: '${lesson.id} should include useful phrases',
        );
      }

      controller.dispose();
    });

    test('helper returns null for unknown lesson IDs', () {
      expect(exampleConversationForLesson('unknown_lesson_id'), isNull);
    });
  });
}
