import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkora/data/daily_topics_data.dart';
import 'package:talkora/models/daily_topic.dart';
import 'package:talkora/models/progress.dart';
import 'package:talkora/providers/talkora_controller.dart';
import 'package:talkora/utils/formatters.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('getDailyTopicForDate', () {
    test('returns the same topic for the same calendar day', () {
      final morning = DateTime(2026, 12, 31, 8, 15);
      final night = DateTime(2026, 12, 31, 23, 45);
      expect(
        getDailyTopicForDate(morning).id,
        getDailyTopicForDate(night).id,
      );
    });

    test('gives a unique topic every day across a full rotation', () {
      final seenIds = <String>{};
      for (var i = 0; i < kDailyTopics.length; i++) {
        final date = DateTime(2026, 12, 1 + i);
        seenIds.add(getDailyTopicForDate(date).id);
      }
      expect(seenIds.length, kDailyTopics.length);
    });

    test('changes on consecutive days and wraps cleanly after rotation', () {
      final day1 = DateTime(2026, 12, 31);
      final day2 = DateTime(2027, 1, 1);
      final wrapped = DateTime(2026, 12, 31 + kDailyTopics.length);

      expect(getDailyTopicForDate(day1).id, isNot(getDailyTopicForDate(day2).id));
      expect(getDailyTopicForDate(day1).id, getDailyTopicForDate(wrapped).id);
    });

    test('handles dates before the 2026 anchor', () {
      final topic = getDailyTopicForDate(DateTime(2025, 11, 15));
      expect(kDailyTopics.map((t) => t.id), contains(topic.id));
    });
  });

  group('DailyTopicCompletion persistence', () {
    test('serializes and deserializes cleanly', () {
      final completion = DailyTopicCompletion(
        topicId: 'daily_small_win',
        dateKey: '2026-12-31',
        completedAt: DateTime(2026, 12, 31, 12, 30),
        userResponse: 'One win was finishing my presentation early. How was your week?',
        overallScore: 88,
      );
      final restored = DailyTopicCompletion.fromJson(completion.toJson());
      expect(restored.topicId, completion.topicId);
      expect(restored.dateKey, completion.dateKey);
      expect(restored.userResponse, completion.userResponse);
      expect(restored.overallScore, 88);
    });

    test('TalkoraProgress.fromJson defaults missing dailyTopicHistory', () {
      final restored = TalkoraProgress.fromJson({'learnerName': 'Sam'});
      expect(restored.dailyTopicHistory, isEmpty);
    });
  });

  group('TalkoraController daily topic flow', () {
    test('completing today topic awards XP, updates streak, and persists', () async {
      final controller = TalkoraController();
      await controller.load();

      final topic = controller.todayDailyTopic;
      expect(controller.isTodayDailyTopicCompleted, isFalse);

      final firstTime = await controller.completeDailyTopic(
        topic: topic,
        userResponse: 'I appreciated how calmly my teammate handled the update. What helped you this week?',
        overallScore: 91,
      );

      expect(firstTime, isTrue);
      expect(controller.isTodayDailyTopicCompleted, isTrue);
      expect(controller.progress.xp, topic.xpReward);
      expect(controller.progress.streakDays, 1);
      expect(controller.dailyActivitiesToday, 1);

      // Updating the same day grants small bonus without inflating activity count.
      final secondTime = await controller.completeDailyTopic(
        topic: topic,
        userResponse: 'Refined response ending with a question: what made you smile today?',
        overallScore: 93,
      );
      expect(secondTime, isFalse);
      expect(controller.progress.xp, topic.xpReward + 5);
      expect(controller.dailyActivitiesToday, 1);
      expect(controller.completedDailyTopicsCount, 1);

      // Persists across reload.
      final reloaded = TalkoraController();
      await reloaded.load();
      expect(reloaded.isTodayDailyTopicCompleted, isTrue);
      final saved = reloaded.dailyTopicCompletionForDate(DateTime.now());
      expect(saved?.dateKey, Formatters.dateKey(DateTime.now()));
      expect(saved?.overallScore, 93);

      controller.dispose();
      reloaded.dispose();
    });

    test('recentDailyTopics returns past days excluding today', () async {
      final controller = TalkoraController();
      await controller.load();

      final ref = DateTime(2026, 12, 31);
      final recent = controller.recentDailyTopics(days: 5, referenceDate: ref);
      expect(recent.length, 5);
      expect(Formatters.dateKey(recent.first.date), '2026-12-30');
      expect(recent.map((e) => e.topic.id).toSet().length, 5);

      controller.dispose();
    });
  });
}
