import 'package:material_ui/material_ui.dart';

import '../models/lesson.dart';
import '../models/reminder.dart';
import '../providers/talkora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/motion.dart';
import '../widgets/section_header.dart';
import 'challenges_screen.dart';
import 'daily_topic_screen.dart';
import 'lesson_detail_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({
    super.key,
    required this.controller,
    this.onNavigateTab,
  });

  final TalkoraController controller;
  final ValueChanged<int>? onNavigateTab;

  Future<void> _pickReminderTime(BuildContext context) async {
    final prefs = controller.reminderPreferences;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: prefs.reminderHour,
        minute: prefs.reminderMinute,
      ),
    );
    if (picked == null) return;
    await controller.updateReminderPreferences(
      prefs.copyWith(
        reminderHour: picked.hour,
        reminderMinute: picked.minute,
      ),
    );
  }

  Future<void> _handleReminderAction(
    BuildContext context,
    AppReminder reminder,
  ) async {
    await controller.markReminderRead(reminder.id);
    if (!context.mounted) return;

    switch (reminder.type) {
      case ReminderType.newTopic:
        final today = DateTime.now();
        Navigator.of(context).push(
          buildSmoothRoute<void>(
            DailyTopicScreen(
              controller: controller,
              topic: controller.todayDailyTopic,
              topicDate: today,
              isToday: true,
            ),
          ),
        );
      case ReminderType.unfinishedLesson:
        Lesson? lesson;
        for (final item in controller.lessons) {
          if (item.id == reminder.lessonId) {
            lesson = item;
            break;
          }
        }
        if (lesson != null) {
          Navigator.of(context).push(
            buildSmoothRoute<void>(
              LessonDetailScreen(
                controller: controller,
                lesson: lesson,
              ),
            ),
          );
        }
      case ReminderType.speakingChallenge:
        Navigator.of(context).push(
          buildSmoothRoute<void>(
            ChallengesScreen(controller: controller),
          ),
        );
      case ReminderType.dailyPractice:
        onNavigateTab?.call(2);
        Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final reminders = controller.activeReminders;
        final unreadCount = controller.unreadRemindersCount;
        final prefs = controller.reminderPreferences;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Notifications & Reminders'),
            actions: [
              if (unreadCount > 0)
                TextButton(
                  onPressed: () => controller.markAllRemindersRead(),
                  child: const Text('Mark all read'),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
            children: [
              // Active Reminders Section
              FadeSlideIn(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: 'Today\'s reminders',
                      subtitle: unreadCount == 0
                          ? 'All caught up!'
                          : '$unreadCount unread ${unreadCount == 1 ? 'reminder' : 'reminders'}',
                    ),
                    const SizedBox(height: 12),
                    if (reminders.isEmpty)
                      const EmptyState(
                        icon: Icons.notifications_none_rounded,
                        title: 'You are all caught up',
                        message:
                            'No pending reminders right now. Toggle reminder categories below to customize your nudges.',
                      )
                    else
                      ...reminders.map((reminder) {
                        final accent = reminder.type.color;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: PressableCard(
                            onTap: () => _handleReminderAction(
                              context,
                              reminder,
                            ),
                            borderColor: reminder.isRead
                                ? colors.outlineVariant
                                : accent.withValues(alpha: 0.36),
                            color: reminder.isRead
                                ? colors.surface
                                : accent.withValues(
                                    alpha: isDark ? 0.14 : 0.05,
                                  ),
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: accent.withValues(
                                      alpha: isDark ? 0.22 : 0.12,
                                    ),
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.sm + 2),
                                  ),
                                  child: Icon(
                                    reminder.type.icon,
                                    size: 20,
                                    color: accent,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              reminder.title,
                                              style: theme.textTheme.titleSmall
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          if (!reminder.isRead)
                                            Container(
                                              width: 8,
                                              height: 8,
                                              decoration: BoxDecoration(
                                                color: accent,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        reminder.message,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          color: colors.onSurfaceVariant,
                                          height: 1.4,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Text(
                                            reminder.actionLabel,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color: accent,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const SizedBox(width: 3),
                                          Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 13,
                                            color: accent,
                                          ),
                                          const Spacer(),
                                          if (!reminder.isRead)
                                            TextButton(
                                              onPressed: () => controller
                                                  .markReminderRead(
                                                reminder.id,
                                              ),
                                              style: TextButton.styleFrom(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 2,
                                                ),
                                                minimumSize: Size.zero,
                                                tapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap,
                                              ),
                                              child: const Text('Mark read'),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Reminder Preferences Section
              FadeSlideIn(
                delay: const Duration(milliseconds: 60),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(
                      title: 'Reminder settings',
                      subtitle:
                          'Saved locally on your device for daily consistency',
                    ),
                    const SizedBox(height: 12),
                    PressableCard(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        children: [
                          SwitchListTile(
                            secondary: Icon(
                              Icons.local_fire_department_outlined,
                              color: ReminderType.dailyPractice.color,
                            ),
                            title: const Text(
                              'Daily practice reminders',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: const Text(
                              'Nudges when your daily goal or challenge is pending',
                            ),
                            value: prefs.dailyPracticeEnabled,
                            onChanged: (value) =>
                                controller.updateReminderPreferences(
                              prefs.copyWith(dailyPracticeEnabled: value),
                            ),
                          ),
                          const Divider(indent: 16, endIndent: 16),
                          SwitchListTile(
                            secondary: Icon(
                              Icons.menu_book_outlined,
                              color: ReminderType.unfinishedLesson.color,
                            ),
                            title: const Text(
                              'Unfinished lessons',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: const Text(
                              'Highlights your next recommended lesson',
                            ),
                            value: prefs.unfinishedLessonsEnabled,
                            onChanged: (value) =>
                                controller.updateReminderPreferences(
                              prefs.copyWith(unfinishedLessonsEnabled: value),
                            ),
                          ),
                          const Divider(indent: 16, endIndent: 16),
                          SwitchListTile(
                            secondary: Icon(
                              Icons.today_outlined,
                              color: ReminderType.newTopic.color,
                            ),
                            title: const Text(
                              'New conversation topics',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: const Text(
                              'Alerts when a fresh daily topic unlocks',
                            ),
                            value: prefs.newTopicsEnabled,
                            onChanged: (value) =>
                                controller.updateReminderPreferences(
                              prefs.copyWith(newTopicsEnabled: value),
                            ),
                          ),
                          const Divider(indent: 16, endIndent: 16),
                          ListTile(
                            leading: Icon(
                              Icons.schedule_outlined,
                              color: colors.primary,
                            ),
                            title: const Text(
                              'Preferred reminder time',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(prefs.formattedTime),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => _pickReminderTime(context),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
