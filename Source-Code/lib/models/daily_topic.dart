import 'lesson.dart';

class DailyConversationTopic {
  const DailyConversationTopic({
    required this.id,
    required this.title,
    required this.question,
    required this.context,
    required this.category,
    required this.difficulty,
    required this.durationMinutes,
    required this.xpReward,
    required this.followUpPrompts,
    required this.usefulPhrases,
    required this.coachingTip,
  });

  final String id;
  final String title;
  final String question;
  final String context;
  final LessonCategory category;
  final LessonDifficulty difficulty;
  final int durationMinutes;
  final int xpReward;
  final List<String> followUpPrompts;
  final List<String> usefulPhrases;
  final String coachingTip;
}

class DailyTopicCompletion {
  const DailyTopicCompletion({
    required this.topicId,
    required this.dateKey,
    required this.completedAt,
    this.userResponse = '',
    this.overallScore,
  });

  final String topicId;
  final String dateKey;
  final DateTime completedAt;
  final String userResponse;
  final int? overallScore;

  Map<String, dynamic> toJson() => {
        'topicId': topicId,
        'dateKey': dateKey,
        'completedAt': completedAt.toIso8601String(),
        'userResponse': userResponse,
        'overallScore': overallScore,
      };

  factory DailyTopicCompletion.fromJson(Map<String, dynamic> json) =>
      DailyTopicCompletion(
        topicId: json['topicId'] as String? ?? '',
        dateKey: json['dateKey'] as String? ?? '',
        completedAt: DateTime.tryParse(json['completedAt'] as String? ?? '') ??
            DateTime.now(),
        userResponse: json['userResponse'] as String? ?? '',
        overallScore: json['overallScore'] as int?,
      );
}
