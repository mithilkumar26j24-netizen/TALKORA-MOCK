import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkora/core/constants.dart';
import 'package:talkora/data/ai_partner_topics_data.dart';
import 'package:talkora/models/ai_partner.dart';
import 'package:talkora/models/lesson.dart';
import 'package:talkora/providers/talkora_controller.dart';
import 'package:talkora/services/ai_partner_engine.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AI conversation partner', () {
    test('provides curated topics across all six categories and supports custom topics', () {
      expect(kAiPartnerTopics.length, 6);
      expect(
        kAiPartnerTopics.map((t) => t.category).toSet(),
        LessonCategory.values.toSet(),
      );

      final custom = createCustomAiTopic(
        'Public library club',
        category: LessonCategory.social,
      );
      expect(custom.title, 'Public library club');
      expect(custom.category, LessonCategory.social);
      expect(custom.openingLine, contains('Public library club'));
    });

    test('evaluateUserMessage detects fillers and builds a cleaner rewrite', () {
      final topic = kAiPartnerTopics.first;
      final evaluation = AiPartnerEngine.evaluateUserMessage(
        userText: 'um I maybe think my week was basically good',
        topic: topic,
        style: PartnerStyle.coach,
      );

      expect(evaluation.feedback.detectedFillers, isNotEmpty);
      expect(evaluation.suggestedRewrite.toLowerCase(), isNot(contains('um ')));
      expect(evaluation.suggestedRewrite, contains('?'));
      expect(evaluation.quickTip, isNotEmpty);
    });

    test('generatePartnerReply responds contextually across styles', () {
      final topic = kAiPartnerTopics[2];
      final coachShort = AiPartnerEngine.generatePartnerReply(
        userText: 'Fine.',
        topic: topic,
        style: PartnerStyle.coach,
        turnIndex: 0,
      );
      expect(coachShort, isNotEmpty);

      final curiousQuestion = AiPartnerEngine.generatePartnerReply(
        userText: 'We shipped the feature early because we prioritized core flows. What do you think?',
        topic: topic,
        style: PartnerStyle.curious,
        turnIndex: 1,
      );
      expect(curiousQuestion, contains('?'));
    });

    test('recordAiPartnerSession persists to session history, XP, and streak', () async {
      final controller = TalkoraController();
      await controller.load();

      final topic = kAiPartnerTopics.first;
      await controller.recordAiPartnerSession(
        topic: topic,
        turnsCompleted: 3,
        clarityScore: 86,
        empathyScore: 90,
        confidenceScore: 84,
      );

      expect(controller.practiceSessionsCount, 1);
      expect(controller.progress.xp, AppConstants.xpPerAiPartnerSession);
      expect(controller.progress.streakDays, 1);
      expect(controller.dailyActivitiesToday, 1);
      expect(
        controller.progress.sessionHistory.first.scenarioTitle,
        contains('AI Partner:'),
      );

      final reloaded = TalkoraController();
      await reloaded.load();
      expect(reloaded.practiceSessionsCount, 1);
      expect(reloaded.progress.sessionHistory.first.usedCustomReplies, isTrue);

      controller.dispose();
      reloaded.dispose();
    });
  });
}
