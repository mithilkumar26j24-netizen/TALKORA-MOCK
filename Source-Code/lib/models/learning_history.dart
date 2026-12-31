import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum HistoryEntryType {
  lesson('Lesson', Icons.menu_book_outlined, AppColors.primary),
  practice('Practice', Icons.forum_outlined, AppColors.accentBlue),
  activity('Activity', Icons.task_alt_rounded, AppColors.accentSage),
  challenge('Challenge', Icons.flag_outlined, AppColors.accentGold);

  const HistoryEntryType(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class LearningHistoryItem {
  const LearningHistoryItem({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.xpEarned,
    required this.completedAt,
  });

  final String id;
  final HistoryEntryType type;
  final String title;
  final String subtitle;
  final int xpEarned;
  final DateTime completedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'title': title,
        'subtitle': subtitle,
        'xpEarned': xpEarned,
        'completedAt': completedAt.toIso8601String(),
      };

  factory LearningHistoryItem.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String?;
    final parsedType = HistoryEntryType.values.firstWhere(
      (entry) => entry.name == typeName,
      orElse: () => HistoryEntryType.activity,
    );
    return LearningHistoryItem(
      id: json['id'] as String? ?? '',
      type: parsedType,
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      xpEarned: json['xpEarned'] as int? ?? 0,
      completedAt: DateTime.tryParse(json['completedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class ConversationNote {
  const ConversationNote({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.createdAt,
    required this.updatedAt,
    this.isPinned = false,
  });

  final String id;
  final String title;
  final String content;
  final String category;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isPinned;

  ConversationNote copyWith({
    String? title,
    String? content,
    String? category,
    DateTime? updatedAt,
    bool? isPinned,
  }) {
    return ConversationNote(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isPinned: isPinned ?? this.isPinned,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'category': category,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'isPinned': isPinned,
      };

  factory ConversationNote.fromJson(Map<String, dynamic> json) =>
      ConversationNote(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        content: json['content'] as String? ?? '',
        category: json['category'] as String? ?? 'Daily Life',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
            DateTime.now(),
        isPinned: json['isPinned'] as bool? ?? false,
      );
}
