import 'lesson.dart';

class QaQuestion {
  const QaQuestion({
    required this.id,
    required this.category,
    required this.difficulty,
    required this.situation,
    required this.question,
    required this.focusSkill,
    required this.coachingHint,
    required this.sampleAnswer,
    required this.feedbackTip,
  });

  final String id;
  final LessonCategory category;
  final LessonDifficulty difficulty;
  final String situation;
  final String question;
  final String focusSkill;
  final String coachingHint;
  final String sampleAnswer;
  final String feedbackTip;
}

class QaAttemptRecord {
  const QaAttemptRecord({
    required this.questionId,
    required this.answer,
    required this.overallScore,
    required this.answeredAt,
  });

  final String questionId;
  final String answer;
  final int overallScore;
  final DateTime answeredAt;

  Map<String, dynamic> toJson() => {
        'questionId': questionId,
        'answer': answer,
        'overallScore': overallScore,
        'answeredAt': answeredAt.toIso8601String(),
      };

  factory QaAttemptRecord.fromJson(Map<String, dynamic> json) =>
      QaAttemptRecord(
        questionId: json['questionId'] as String? ?? '',
        answer: json['answer'] as String? ?? '',
        overallScore: json['overallScore'] as int? ?? 0,
        answeredAt: DateTime.tryParse(json['answeredAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
