import 'lesson.dart';

class DialogueOption {
  const DialogueOption({
    required this.text,
    required this.toneTag,
    required this.coachTip,
    required this.clarityScore,
    required this.empathyScore,
    required this.confidenceScore,
    this.nextNodeId,
  });

  final String text;
  final String toneTag;
  final String coachTip;
  final int clarityScore;
  final int empathyScore;
  final int confidenceScore;
  final String? nextNodeId;

  int get averageScore =>
      ((clarityScore + empathyScore + confidenceScore) / 3).round();
}

class DialogueNode {
  const DialogueNode({
    required this.id,
    required this.partnerLine,
    required this.partnerMood,
    required this.goalHint,
    required this.options,
  });

  final String id;
  final String partnerLine;
  final String partnerMood;
  final String goalHint;
  final List<DialogueOption> options;
}

class RoleplayScenario {
  const RoleplayScenario({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.partnerName,
    required this.partnerRole,
    required this.setting,
    required this.category,
    required this.difficulty,
    required this.durationMinutes,
    required this.objective,
    required this.xpReward,
    required this.nodes,
  });

  final String id;
  final String title;
  final String subtitle;
  final String partnerName;
  final String partnerRole;
  final String setting;
  final LessonCategory category;
  final LessonDifficulty difficulty;
  final int durationMinutes;
  final String objective;
  final int xpReward;
  final List<DialogueNode> nodes;

  DialogueNode nodeById(String id) {
    return nodes.firstWhere(
      (node) => node.id == id,
      orElse: () => nodes.first,
    );
  }
}

class CommunicationFeedback {
  const CommunicationFeedback({
    required this.clarity,
    required this.empathy,
    required this.confidence,
    required this.summary,
    required this.strengths,
    required this.improvements,
    required this.detectedFillers,
  });

  final int clarity;
  final int empathy;
  final int confidence;
  final String summary;
  final List<String> strengths;
  final List<String> improvements;
  final List<String> detectedFillers;

  int get overall => ((clarity + empathy + confidence) / 3).round();
}

enum DrillType {
  reframe('Reframe It', 'Choose a clearer, warmer way to say it'),
  fillerBuster('Filler Buster', 'Swap weak hedges for confident openings'),
  openQuestion('Open Questions', 'Pick the prompt that invites depth'),
  toneCheck('Tone Check', 'Match the tone to the moment');

  const DrillType(this.label, this.description);

  final String label;
  final String description;
}

class DrillItem {
  const DrillItem({
    required this.id,
    required this.type,
    required this.category,
    required this.situation,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final DrillType type;
  final LessonCategory category;
  final String situation;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}
