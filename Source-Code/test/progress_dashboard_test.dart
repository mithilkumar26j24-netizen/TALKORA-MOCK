import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkora/providers/talkora_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Progress dashboard metrics & achievements', () {
    test('computes completed activities across drills, topics, Q&A, guided, and challenges', () async {
      final controller = TalkoraController();
      await controller.load();

      expect(controller.completedLessonsCount, 0);
      expect(controller.completedActivitiesCount, 0);
      expect(controller.practiceSessionsCount, 0);
      expect(controller.unlockedAchievementsCount, 0);

      await controller.completeLesson(controller.lessons.first);
      await controller.completeDrill(controller.drills.first, correct: true);
      await controller.completeGuidedConversation(
        controller.guidedConversations.first,
      );
      await controller.submitQaAnswer(
        question: controller.qaQuestions.first,
        answer: 'Good morning! How is your week going so far?',
        overallScore: 85,
      );
      await controller.completeDailyTopic(
        topic: controller.todayDailyTopic,
        userResponse: 'One win was finishing early. What about you?',
        overallScore: 88,
      );
      // Pick a single-step daily challenge (or finish targetCount steps).
      final dailyCh = controller.dailyChallenges.firstWhere(
        (c) => c.targetCount == 1,
      );
      await controller.logChallengeStep(dailyCh);

      expect(controller.completedLessonsCount, 1);
      expect(controller.completedActivitiesCount, 5);
      expect(controller.overallLearningProgress, greaterThan(0));
      expect(controller.overallLearningProgress, lessThanOrEqualTo(1));

      final achievements = controller.learningAchievements;
      expect(achievements.length, 14);

      final firstLessonBadge =
          achievements.firstWhere((a) => a.id == 'first_lesson');
      final explorerBadge =
          achievements.firstWhere((a) => a.id == 'activity_explorer');
      final challengeBadge =
          achievements.firstWhere((a) => a.id == 'challenge_taker');
      expect(firstLessonBadge.isUnlocked, isTrue);
      expect(explorerBadge.isUnlocked, isTrue);
      expect(challengeBadge.isUnlocked, isTrue);

      controller.dispose();
    });

    test('unlocks First Practice badge after an AI partner session', () async {
      final controller = TalkoraController();
      await controller.load();

      await controller.recordAiPartnerSession(
        topic: controller.aiPartnerTopics.first,
        turnsCompleted: 2,
        clarityScore: 85,
        empathyScore: 88,
        confidenceScore: 82,
      );

      expect(controller.practiceSessionsCount, 1);
      final badge = controller.learningAchievements
          .firstWhere((a) => a.id == 'first_session');
      expect(badge.isUnlocked, isTrue);

      controller.dispose();
    });
  });
}
