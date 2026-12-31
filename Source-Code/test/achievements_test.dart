import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkora/models/achievement.dart';
import 'package:talkora/providers/talkora_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Achievement badges', () {
    test('provides 14 tiered badges across lessons, streaks, challenges, and practice', () async {
      final controller = TalkoraController();
      await controller.load();

      expect(controller.learningAchievements.length, 14);
      expect(
        controller.achievementsInCategory(AchievementCategory.lessons).length,
        4,
      );
      expect(
        controller.achievementsInCategory(AchievementCategory.streaks).length,
        3,
      );
      expect(
        controller
            .achievementsInCategory(AchievementCategory.challenges)
            .length,
        3,
      );
      expect(
        controller.achievementsInCategory(AchievementCategory.practice).length,
        4,
      );

      final tiers = controller.learningAchievements.map((b) => b.tier).toSet();
      expect(tiers, AchievementTier.values.toSet());

      controller.dispose();
    });

    test('unlocks lesson and challenge badges as milestones are completed', () async {
      final controller = TalkoraController();
      await controller.load();

      // Complete 5 lessons -> unlocks First Lesson + Quick Learner.
      for (final lesson in controller.lessons.take(5)) {
        await controller.completeLesson(lesson);
      }
      final lessonBadges =
          controller.achievementsInCategory(AchievementCategory.lessons);
      expect(
        lessonBadges.firstWhere((b) => b.id == 'first_lesson').isUnlocked,
        isTrue,
      );
      expect(
        lessonBadges.firstWhere((b) => b.id == 'quick_learner').isUnlocked,
        isTrue,
      );
      expect(
        lessonBadges.firstWhere((b) => b.id == 'dedicated_student').isUnlocked,
        isFalse,
      );

      // Complete 3 single-step daily challenges -> unlocks Challenge Taker + Builder.
      final singleStepDaily = controller.dailyChallenges
          .where((c) => c.targetCount == 1)
          .take(3)
          .toList();
      for (final ch in singleStepDaily) {
        await controller.logChallengeStep(ch);
      }
      final chBadges =
          controller.achievementsInCategory(AchievementCategory.challenges);
      expect(
        chBadges.firstWhere((b) => b.id == 'challenge_taker').isUnlocked,
        isTrue,
      );
      expect(
        chBadges.firstWhere((b) => b.id == 'challenge_builder').isUnlocked,
        isTrue,
      );
      expect(
        chBadges.firstWhere((b) => b.id == 'challenge_champion').isUnlocked,
        isFalse,
      );

      controller.dispose();
    });
  });
}
