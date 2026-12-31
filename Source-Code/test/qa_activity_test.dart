import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkora/core/constants.dart';
import 'package:talkora/models/lesson.dart';
import 'package:talkora/models/progress.dart';
import 'package:talkora/models/qa_activity.dart';
import 'package:talkora/providers/talkora_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Q&A activities', () {
    test('covers all six categories with hints, samples, and takeaways', () async {
      final controller = TalkoraController();
      await controller.load();

      expect(controller.qaQuestions.length, 8);
      final covered = controller.qaQuestions.map((q) => q.category).toSet();
      expect(covered, LessonCategory.values.toSet());

      for (final q in controller.qaQuestions) {
        expect(q.situation.trim(), isNotEmpty);
        expect(q.question.trim(), isNotEmpty);
        expect(q.coachingHint.trim(), isNotEmpty);
        expect(q.sampleAnswer.trim(), isNotEmpty);
        expect(q.feedbackTip.trim(), isNotEmpty);
      }

      controller.dispose();
    });

    test('QaAttemptRecord serializes cleanly and progress defaults missing qaHistory', () {
      final record = QaAttemptRecord(
        questionId: 'qa_small_talk_opener',
        answer: 'Good morning! How is your week going so far?',
        overallScore: 86,
        answeredAt: DateTime(2026, 12, 31, 13, 10),
      );
      final restored = QaAttemptRecord.fromJson(record.toJson());
      expect(restored.questionId, record.questionId);
      expect(restored.answer, record.answer);
      expect(restored.overallScore, 86);

      final legacy = TalkoraProgress.fromJson({'learnerName': 'Sam'});
      expect(legacy.qaHistory, isEmpty);
    });

    test('submitQaAnswer awards XP, updates streak, averages scores, and persists', () async {
      final controller = TalkoraController();
      await controller.load();

      final q1 = controller.qaQuestions[0];
      final q2 = controller.qaQuestions[1];
      expect(controller.isQaCompleted(q1.id), isFalse);

      final first = await controller.submitQaAnswer(
        question: q1,
        answer: 'Good morning! Have you lived in the building long?',
        overallScore: 82,
      );
      expect(first, isTrue);
      expect(controller.isQaCompleted(q1.id), isTrue);
      expect(controller.progress.xp, AppConstants.xpPerQaAnswer);
      expect(controller.progress.streakDays, 1);
      expect(controller.dailyActivitiesToday, 1);

      // Revising updates score and grants +5 XP without inflating completed count.
      final retry = await controller.submitQaAnswer(
        question: q1,
        answer: 'Good morning! The lobby flowers look lovely today. Have you lived here long?',
        overallScore: 92,
      );
      expect(retry, isFalse);
      expect(controller.completedQaCount, 1);
      expect(controller.progress.xp, AppConstants.xpPerQaAnswer + 5);
      expect(controller.dailyActivitiesToday, 1);

      await controller.submitQaAnswer(
        question: q2,
        answer: 'Thank you for staying a moment — could we review my outline together?',
        overallScore: 88,
      );
      expect(controller.completedQaCount, 2);
      expect(controller.averageQaScore, closeTo(90.0, 0.01));

      final reloaded = TalkoraController();
      await reloaded.load();
      expect(reloaded.completedQaCount, 2);
      expect(reloaded.qaAttemptForQuestion(q1.id)?.overallScore, 92);

      controller.dispose();
      reloaded.dispose();
    });
  });
}
