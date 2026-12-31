import 'lesson.dart';

enum ChallengeCadence {
  daily('Daily'),
  weekly('Weekly');

  const ChallengeCadence(this.label);

  final String label;
}

class SpeakingChallenge {
  const SpeakingChallenge({
    required this.id,
    required this.cadence,
    required this.title,
    required this.prompt,
    required this.description,
    required this.category,
    required this.xpReward,
    required this.tips,
    this.targetCount = 1,
  });

  final String id;
  final ChallengeCadence cadence;
  final String title;
  final String prompt;
  final String description;
  final LessonCategory category;
  final int xpReward;
  final List<String> tips;
  final int targetCount;
}

class ChallengeProgressRecord {
  const ChallengeProgressRecord({
    required this.challengeId,
    required this.periodKey,
    required this.currentCount,
    this.completedAt,
  });

  final String challengeId;
  final String periodKey;
  final int currentCount;
  final DateTime? completedAt;

  bool get isCompleted => completedAt != null;

  Map<String, dynamic> toJson() => {
        'challengeId': challengeId,
        'periodKey': periodKey,
        'currentCount': currentCount,
        'completedAt': completedAt?.toIso8601String(),
      };

  factory ChallengeProgressRecord.fromJson(Map<String, dynamic> json) =>
      ChallengeProgressRecord(
        challengeId: json['challengeId'] as String? ?? '',
        periodKey: json['periodKey'] as String? ?? '',
        currentCount: json['currentCount'] as int? ?? 0,
        completedAt: json['completedAt'] == null
            ? null
            : DateTime.tryParse(json['completedAt'] as String),
      );
}
