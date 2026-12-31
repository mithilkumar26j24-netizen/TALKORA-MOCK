import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkora/models/lesson.dart';
import 'package:talkora/providers/talkora_controller.dart';
import 'package:talkora/utils/formatters.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('TalkoraController.searchContent', () {
    test('finds matching lessons, daily topics, and roleplays across app', () async {
      final controller = TalkoraController();
      await controller.load();

      final results = controller.searchContent('interview');
      expect(results.lessons.map((l) => l.id), contains('interviews_star_stories'));
      expect(results.dailyTopics, isNotEmpty);
      expect(results.scenarios.map((s) => s.id), contains('job_interview_intro'));
      expect(results.totalCount, greaterThanOrEqualTo(3));

      controller.dispose();
    });

    test('supports case-insensitive multi-word search', () async {
      final controller = TalkoraController();
      await controller.load();

      final results = controller.searchContent('  CALM feedback  ');
      expect(
        results.dailyTopics.map((t) => t.id),
        contains('daily_feedback_habit'),
      );

      controller.dispose();
    });

    test('filters results by conversation category', () async {
      final controller = TalkoraController();
      await controller.load();

      final workplaceResults = controller.searchContent(
        'feedback',
        category: LessonCategory.workplace,
      );
      expect(
        workplaceResults.lessons.every(
          (l) => l.category == LessonCategory.workplace,
        ),
        isTrue,
      );
      expect(
        workplaceResults.dailyTopics.every(
          (t) => t.category == LessonCategory.workplace,
        ),
        isTrue,
      );
      expect(
        workplaceResults.lessons.map((l) => l.id),
        contains('workplace_feedback'),
      );

      controller.dispose();
    });

    test('ranks title matches before body-only matches', () async {
      final controller = TalkoraController();
      await controller.load();

      final results = controller.searchContent('feedback');
      expect(results.lessons.first.id, 'workplace_feedback');
      expect(results.dailyTopics.first.id, 'daily_feedback_habit');

      controller.dispose();
    });

    test('returns empty results when nothing matches', () async {
      final controller = TalkoraController();
      await controller.load();

      final results = controller.searchContent('zzzznotfoundterm');
      expect(results.isEmpty, isTrue);
      expect(results.totalCount, 0);

      controller.dispose();
    });

    test('dateForDailyTopic resolves a valid rotation date', () async {
      final controller = TalkoraController();
      await controller.load();

      final ref = DateTime(2026, 12, 31);
      final target = controller.dailyTopics.last;
      final date = controller.dateForDailyTopic(target, referenceDate: ref);
      expect(controller.dailyTopicForDate(date).id, target.id);

      final todayTopic = controller.dailyTopicForDate(ref);
      expect(
        Formatters.dateKey(
          controller.dateForDailyTopic(todayTopic, referenceDate: ref),
        ),
        Formatters.dateKey(ref),
      );

      controller.dispose();
    });
  });
}
