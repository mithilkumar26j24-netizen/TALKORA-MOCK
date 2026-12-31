import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkora/models/progress.dart';
import 'package:talkora/models/reminder.dart';
import 'package:talkora/providers/talkora_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Notifications & reminders', () {
    test('generates reminders for daily practice, new topic, and unfinished lesson', () async {
      final controller = TalkoraController();
      await controller.load();

      final types = controller.activeReminders.map((r) => r.type).toSet();
      expect(types, contains(ReminderType.dailyPractice));
      expect(types, contains(ReminderType.newTopic));
      expect(types, contains(ReminderType.unfinishedLesson));
      expect(controller.unreadRemindersCount, greaterThanOrEqualTo(3));

      controller.dispose();
    });

    test('markReminderRead and markAllRemindersRead persist across reload', () async {
      final controller = TalkoraController();
      await controller.load();

      final first = controller.activeReminders.first;
      final initialUnread = controller.unreadRemindersCount;
      await controller.markReminderRead(first.id);
      expect(controller.unreadRemindersCount, initialUnread - 1);

      await controller.markAllRemindersRead();
      expect(controller.unreadRemindersCount, 0);

      final reloaded = TalkoraController();
      await reloaded.load();
      expect(reloaded.unreadRemindersCount, 0);

      controller.dispose();
      reloaded.dispose();
    });

    test('updating reminder preferences hides disabled reminder types and persists', () async {
      final controller = TalkoraController();
      await controller.load();

      await controller.updateReminderPreferences(
        const ReminderPreferences(
          dailyPracticeEnabled: false,
          unfinishedLessonsEnabled: true,
          newTopicsEnabled: false,
          reminderHour: 8,
          reminderMinute: 30,
        ),
      );

      expect(controller.reminderPreferences.formattedTime, '8:30 AM');
      final types = controller.activeReminders.map((r) => r.type).toSet();
      expect(types, {ReminderType.unfinishedLesson});

      final reloaded = TalkoraController();
      await reloaded.load();
      expect(reloaded.reminderPreferences.dailyPracticeEnabled, isFalse);
      expect(reloaded.reminderPreferences.newTopicsEnabled, isFalse);
      expect(reloaded.reminderPreferences.formattedTime, '8:30 AM');

      controller.dispose();
      reloaded.dispose();
    });

    test('TalkoraProgress.fromJson defaults missing reminder fields cleanly', () {
      final legacy = TalkoraProgress.fromJson({'learnerName': 'Alex'});
      expect(legacy.reminderPreferences.dailyPracticeEnabled, isTrue);
      expect(legacy.reminderPreferences.formattedTime, '7:00 PM');
      expect(legacy.readReminderIds, isEmpty);
    });
  });
}
