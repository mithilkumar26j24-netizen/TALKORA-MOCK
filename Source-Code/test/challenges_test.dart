import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkora/data/challenges_data.dart';
import 'package:talkora/models/challenge.dart';
import 'package:talkora/models/progress.dart';
import 'package:talkora/providers/talkora_controller.dart';
import 'package:talkora/utils/formatters.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Speaking challenges rotation & period keys', () {
    test('daily challenge is deterministic per day and covers all 7 challenges', () {
      final morning = DateTime(2026, 12, 31, 9, 0);
      final evening = DateTime(2026, 12, 31, 22, 0);
      expect(
        getDailyChallengeForDate(morning).id,
        getDailyChallengeForDate(evening).id,
      );

      final seen = <String>{};
      for (var i = 0; i < kDailyChallenges.length; i++) {
        seen.add(getDailyChallengeForDate(DateTime(2026, 12, 1 + i)).id);
      }
      expect(seen.length, kDailyChallenges.length);
    });

    test('weeklyPeriodKey groups Monday through Sunday together', () {
      final monday = DateTime(2026, 12, 28);
      final thursday = DateTime(2026, 12, 31);
      final sunday = DateTime(2027, 1, 3);
      final nextMonday = DateTime(2027, 1, 4);

      expect(
        weeklyChallengePeriodKey(monday),
        weeklyChallengePeriodKey(thursday),
      );
      expect(
        weeklyChallengePeriodKey(thursday),
        weeklyChallengePeriodKey(sunday),
      );
      expect(
        weeklyChallengePeriodKey(sunday),
        isNot(weeklyChallengePeriodKey(nextMonday)),
      );
      expect(Formatters.timeUntilNextWeek(now: thursday), isNotEmpty);
    });

    test('ChallengeProgressRecord serializes and progress defaults missing list', () {
      final record = ChallengeProgressRecord(
        challengeId: 'weekly_ch_3_days',
        periodKey: 'W-2026-12-28',
        currentCount: 3,
        completedAt: DateTime(2026, 12, 31, 13, 15),
      );
      final restored = ChallengeProgressRecord.fromJson(record.toJson());
      expect(restored.challengeId, record.challengeId);
      expect(restored.periodKey, record.periodKey);
      expect(restored.currentCount, 3);
      expect(restored.isCompleted, isTrue);

      final legacy = TalkoraProgress.fromJson({'learnerName': 'Alex'});
      expect(legacy.challengeRecords, isEmpty);
    });
  });

  group('TalkoraController speaking challenges', () {
    test('tracks multi-step weekly progress, awards XP, and persists', () async {
      final controller = TalkoraController();
      await controller.load();

      final weekly = controller.weeklyChallenges.first; // targetCount == 3
      final now = DateTime(2026, 12, 31, 13, 0);

      final step1Done = await controller.logChallengeStep(weekly, now: now);
      expect(step1Done, isFalse);
      expect(controller.challengeProgressCount(weekly, now: now), 1);
      expect(controller.isChallengeCompleted(weekly, now: now), isFalse);
      expect(controller.progress.xp, 10);

      await controller.logChallengeStep(weekly, now: now);
      expect(controller.challengeProgressCount(weekly, now: now), 2);
      expect(controller.progress.xp, 20);

      final step3Done = await controller.logChallengeStep(weekly, now: now);
      expect(step3Done, isTrue);
      expect(controller.isChallengeCompleted(weekly, now: now), isTrue);
      expect(controller.progress.xp, 20 + weekly.xpReward);
      expect(controller.progress.streakDays, 1);

      // Extra tap after completion awards nothing.
      final extra = await controller.logChallengeStep(weekly, now: now);
      expect(extra, isFalse);
      expect(controller.progress.xp, 20 + weekly.xpReward);

      // Persists across reload.
      final reloaded = TalkoraController();
      await reloaded.load();
      expect(reloaded.isChallengeCompleted(weekly, now: now), isTrue);

      controller.dispose();
      reloaded.dispose();
    });
  });
}
