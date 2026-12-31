import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkora/models/lesson.dart';
import 'package:talkora/providers/talkora_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Structured learning tracks', () {
    test('defines all three core learning tracks ordered by difficulty', () async {
      final controller = TalkoraController();
      await controller.load();

      expect(
        LearningTrack.values.map((t) => t.label).toList(),
        [
          'Communication Skills',
          'Conversation Techniques',
          'Speaking Confidently',
        ],
      );

      expect(
        controller.lessonsInTrack(LearningTrack.communicationSkills).length,
        8,
      );
      expect(
        controller.lessonsInTrack(LearningTrack.conversationTechniques).length,
        9,
      );
      expect(
        controller.lessonsInTrack(LearningTrack.speakingConfidently).length,
        7,
      );

      for (final track in LearningTrack.values) {
        final lessons = controller.lessonsInTrack(track);
        for (var i = 1; i < lessons.length; i++) {
          expect(
            lessons[i].difficulty.index,
            greaterThanOrEqualTo(lessons[i - 1].difficulty.index),
          );
        }
      }

      expect(controller.lessons.length, 24);
      controller.dispose();
    });

    test('trackProgress and nextLessonInTrack update after completion', () async {
      final controller = TalkoraController();
      await controller.load();

      const track = LearningTrack.speakingConfidently;
      expect(controller.completedLessonsInTrack(track), 0);
      expect(controller.trackProgress(track), 0);

      final first = controller.nextLessonInTrack(track);
      expect(first, isNotNull);
      expect(first!.difficulty, LessonDifficulty.beginner);

      await controller.completeLesson(first);
      expect(controller.completedLessonsInTrack(track), 1);
      expect(controller.trackProgress(track), closeTo(1 / 7, 0.001));

      final second = controller.nextLessonInTrack(track);
      expect(second?.id, isNot(first.id));

      controller.dispose();
    });

    test('search includes speaking confidently lessons and track labels', () async {
      final controller = TalkoraController();
      await controller.load();

      final fillerResults = controller.searchContent('filler');
      expect(
        fillerResults.lessons.map((l) => l.id),
        contains('speaking_drop_fillers'),
      );

      final trackResults = controller.searchContent('speaking confidently');
      expect(trackResults.lessons.length, 7);

      controller.dispose();
    });
  });
}
