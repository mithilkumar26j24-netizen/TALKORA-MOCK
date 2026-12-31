import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum ReminderType {
  dailyPractice(
    'Daily Practice',
    Icons.local_fire_department_outlined,
    AppColors.accentGold,
  ),
  unfinishedLesson(
    'Unfinished Lesson',
    Icons.menu_book_outlined,
    AppColors.primary,
  ),
  newTopic(
    'New Topic',
    Icons.today_outlined,
    AppColors.secondary,
  ),
  speakingChallenge(
    'Challenge',
    Icons.flag_outlined,
    AppColors.accentBlue,
  );

  const ReminderType(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class ReminderPreferences {
  const ReminderPreferences({
    this.dailyPracticeEnabled = true,
    this.unfinishedLessonsEnabled = true,
    this.newTopicsEnabled = true,
    this.reminderHour = 19,
    this.reminderMinute = 0,
  });

  final bool dailyPracticeEnabled;
  final bool unfinishedLessonsEnabled;
  final bool newTopicsEnabled;
  final int reminderHour;
  final int reminderMinute;

  String get formattedTime {
    final period = reminderHour >= 12 ? 'PM' : 'AM';
    final displayHour = reminderHour % 12 == 0 ? 12 : reminderHour % 12;
    final displayMinute = reminderMinute.toString().padLeft(2, '0');
    return '$displayHour:$displayMinute $period';
  }

  ReminderPreferences copyWith({
    bool? dailyPracticeEnabled,
    bool? unfinishedLessonsEnabled,
    bool? newTopicsEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return ReminderPreferences(
      dailyPracticeEnabled: dailyPracticeEnabled ?? this.dailyPracticeEnabled,
      unfinishedLessonsEnabled:
          unfinishedLessonsEnabled ?? this.unfinishedLessonsEnabled,
      newTopicsEnabled: newTopicsEnabled ?? this.newTopicsEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }

  Map<String, dynamic> toJson() => {
        'dailyPracticeEnabled': dailyPracticeEnabled,
        'unfinishedLessonsEnabled': unfinishedLessonsEnabled,
        'newTopicsEnabled': newTopicsEnabled,
        'reminderHour': reminderHour,
        'reminderMinute': reminderMinute,
      };

  factory ReminderPreferences.fromJson(Map<String, dynamic> json) =>
      ReminderPreferences(
        dailyPracticeEnabled: json['dailyPracticeEnabled'] as bool? ?? true,
        unfinishedLessonsEnabled:
            json['unfinishedLessonsEnabled'] as bool? ?? true,
        newTopicsEnabled: json['newTopicsEnabled'] as bool? ?? true,
        reminderHour: (json['reminderHour'] as int? ?? 19).clamp(0, 23),
        reminderMinute: (json['reminderMinute'] as int? ?? 0).clamp(0, 59),
      );
}

class AppReminder {
  const AppReminder({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.isRead,
    this.lessonId,
  });

  final String id;
  final ReminderType type;
  final String title;
  final String message;
  final String actionLabel;
  final bool isRead;
  final String? lessonId;
}
