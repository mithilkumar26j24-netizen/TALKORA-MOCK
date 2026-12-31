import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum LessonCategory {
  dailyLife(
    'Daily Life',
    'Everyday routines, errands, and warm casual chats',
    Icons.coffee_outlined,
    AppColors.primary,
  ),
  education(
    'Education',
    'Class discussions, study groups, and talking with mentors',
    Icons.school_outlined,
    AppColors.accentPlum,
  ),
  workplace(
    'Workplace',
    'Meetings, clear requests, feedback, and team alignment',
    Icons.work_outline,
    AppColors.accentBlue,
  ),
  interviews(
    'Interviews',
    'Self-introductions, behavioral stories, and confident answers',
    Icons.badge_outlined,
    AppColors.accentSage,
  ),
  social(
    'Social Situations',
    'Active listening, empathy, friendships, and calm boundaries',
    Icons.groups_outlined,
    AppColors.secondary,
  ),
  speaking(
    'Public Speaking',
    'Storytelling, pitches, clarity, and confident presence',
    Icons.record_voice_over_outlined,
    AppColors.accentGold,
  );

  const LessonCategory(this.label, this.description, this.icon, this.color);

  final String label;
  final String description;
  final IconData icon;
  final Color color;
}

enum LearningTrack {
  communicationSkills(
    'Communication Skills',
    'Clarity, active listening, calm feedback, and respectful boundaries',
    Icons.hearing_outlined,
    AppColors.accentBlue,
  ),
  conversationTechniques(
    'Conversation Techniques',
    'Warm openings, follow-ups, class dialogue, and interview structure',
    Icons.forum_outlined,
    AppColors.primary,
  ),
  speakingConfidently(
    'Speaking Confidently',
    'Storytelling, removing filler words, pacing, and vocal presence',
    Icons.record_voice_over_outlined,
    AppColors.accentGold,
  );

  const LearningTrack(this.label, this.description, this.icon, this.color);

  final String label;
  final String description;
  final IconData icon;
  final Color color;
}

enum LessonDifficulty {
  beginner('Beginner'),
  intermediate('Intermediate'),
  advanced('Advanced');

  const LessonDifficulty(this.label);

  final String label;
}

class PhraseComparison {
  const PhraseComparison({
    required this.insteadOf,
    required this.trySaying,
    required this.whyItWorks,
  });

  final String insteadOf;
  final String trySaying;
  final String whyItWorks;
}

class LessonCheckQuestion {
  const LessonCheckQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class LessonStep {
  const LessonStep({
    required this.title,
    required this.body,
    required this.takeaway,
    this.comparison,
    this.keyPhrases = const [],
  });

  final String title;
  final String body;
  final String takeaway;
  final PhraseComparison? comparison;
  final List<String> keyPhrases;
}

class ExampleDialogueLine {
  const ExampleDialogueLine({
    required this.speaker,
    required this.text,
    required this.explanation,
    this.isFirstSpeaker = true,
  });

  final String speaker;
  final String text;
  final String explanation;
  final bool isFirstSpeaker;
}

class ExampleConversation {
  const ExampleConversation({
    required this.setting,
    required this.firstSpeakerRole,
    required this.secondSpeakerRole,
    required this.lines,
    required this.usefulPhrases,
  });

  final String setting;
  final String firstSpeakerRole;
  final String secondSpeakerRole;
  final List<ExampleDialogueLine> lines;
  final List<String> usefulPhrases;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.track,
    required this.difficulty,
    required this.durationMinutes,
    required this.summary,
    required this.steps,
    required this.checkQuestion,
    required this.xpReward,
  });

  final String id;
  final String title;
  final String subtitle;
  final LessonCategory category;
  final LearningTrack track;
  final LessonDifficulty difficulty;
  final int durationMinutes;
  final String summary;
  final List<LessonStep> steps;
  final LessonCheckQuestion checkQuestion;
  final int xpReward;
}

class PhraseEntry {
  const PhraseEntry({
    required this.id,
    required this.phrase,
    required this.context,
    required this.category,
    this.isCustom = false,
  });

  final String id;
  final String phrase;
  final String context;
  final String category;
  final bool isCustom;

  Map<String, dynamic> toJson() => {
        'id': id,
        'phrase': phrase,
        'context': context,
        'category': category,
        'isCustom': isCustom,
      };

  factory PhraseEntry.fromJson(Map<String, dynamic> json) => PhraseEntry(
        id: json['id'] as String,
        phrase: json['phrase'] as String,
        context: json['context'] as String? ?? '',
        category: json['category'] as String? ?? 'Daily Life',
        isCustom: json['isCustom'] as bool? ?? false,
      );
}
