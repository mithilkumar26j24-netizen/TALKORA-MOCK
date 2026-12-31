import 'lesson.dart';

class SampleResponse {
  const SampleResponse({
    required this.label,
    required this.text,
    required this.whyItWorks,
  });

  final String label;
  final String text;
  final String whyItWorks;
}

class GuidedPromptStep {
  const GuidedPromptStep({
    required this.id,
    required this.stageLabel,
    required this.partnerPrompt,
    required this.guidedHint,
    required this.sentenceStarters,
    required this.sampleResponses,
  });

  final String id;
  final String stageLabel;
  final String partnerPrompt;
  final String guidedHint;
  final List<String> sentenceStarters;
  final List<SampleResponse> sampleResponses;
}

class GuidedConversation {
  const GuidedConversation({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.partnerName,
    required this.setting,
    required this.category,
    required this.difficulty,
    required this.durationMinutes,
    required this.xpReward,
    required this.steps,
  });

  final String id;
  final String title;
  final String subtitle;
  final String partnerName;
  final String setting;
  final LessonCategory category;
  final LessonDifficulty difficulty;
  final int durationMinutes;
  final int xpReward;
  final List<GuidedPromptStep> steps;
}
