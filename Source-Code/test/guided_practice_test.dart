import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkora/models/lesson.dart';
import 'package:talkora/models/progress.dart';
import 'package:talkora/providers/talkora_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Guided conversation practice', () {
    test('provides a guided practice with steps, starters, and samples for every category', () async {
      final controller = TalkoraController();
      await controller.load();

      expect(controller.guidedConversations.length, 6);
      final coveredCategories =
          controller.guidedConversations.map((c) => c.category).toSet();
      expect(coveredCategories, LessonCategory.values.toSet());

      for (final conversation in controller.guidedConversations) {
        expect(conversation.steps.length, 3);
        for (final step in conversation.steps) {
          expect(step.partnerPrompt.trim(), isNotEmpty);
          expect(step.guidedHint.trim(), isNotEmpty);
          expect(step.sentenceStarters, isNotEmpty);
          expect(step.sampleResponses.length, greaterThanOrEqualTo(2));
          for (final sample in step.sampleResponses) {
            expect(sample.text.trim(), isNotEmpty);
            expect(sample.whyItWorks.trim(), isNotEmpty);
          }
        }
      }

      controller.dispose();
    });

    test('TalkoraProgress.fromJson defaults missing completedGuidedIds', () {
      final progress = TalkoraProgress.fromJson({'learnerName': 'Alex'});
      expect(progress.completedGuidedIds, isEmpty);
    });

    test('completeGuidedConversation awards XP, updates streak, and persists', () async {
      final controller = TalkoraController();
      await controller.load();

      final item = controller.guidedConversations.first;
      expect(controller.isGuidedCompleted(item.id), isFalse);

      final firstTime = await controller.completeGuidedConversation(item);
      expect(firstTime, isTrue);
      expect(controller.isGuidedCompleted(item.id), isTrue);
      expect(controller.completedGuidedCount, 1);
      expect(controller.progress.xp, item.xpReward);
      expect(controller.progress.streakDays, 1);
      expect(controller.dailyActivitiesToday, 1);

      // Repeat awards smaller refresher XP.
      final repeat = await controller.completeGuidedConversation(item);
      expect(repeat, isFalse);
      expect(controller.progress.xp, item.xpReward + 10);
      expect(controller.completedGuidedCount, 1);

      // Persists across reload.
      final reloaded = TalkoraController();
      await reloaded.load();
      expect(reloaded.isGuidedCompleted(item.id), isTrue);
      expect(reloaded.completedGuidedCount, 1);

      controller.dispose();
      reloaded.dispose();
    });
  });
}
