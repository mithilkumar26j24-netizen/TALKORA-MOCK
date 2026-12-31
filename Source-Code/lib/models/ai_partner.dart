import 'lesson.dart';
import 'scenario.dart';

enum PartnerStyle {
  supportive(
    'Warm & Supportive',
    'Encouraging replies with gentle suggestions',
  ),
  coach(
    'Coach & Direct',
    'Sharp feedback focused on clarity and impact',
  ),
  curious(
    'Curious Peer',
    'Natural back-and-forth with engaging follow-ups',
  );

  const PartnerStyle(this.label, this.description);

  final String label;
  final String description;
}

class AiPartnerTopic {
  const AiPartnerTopic({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.openingLine,
    required this.starterSuggestions,
    required this.followUpPool,
    required this.sampleRewrites,
  });

  final String id;
  final String title;
  final String description;
  final LessonCategory category;
  final String openingLine;
  final List<String> starterSuggestions;
  final List<String> followUpPool;
  final List<String> sampleRewrites;
}

class AiTurnEvaluation {
  const AiTurnEvaluation({
    required this.feedback,
    required this.suggestedRewrite,
    required this.quickTip,
  });

  final CommunicationFeedback feedback;
  final String suggestedRewrite;
  final String quickTip;
}

class AiChatMessage {
  const AiChatMessage({
    required this.id,
    required this.isUser,
    required this.text,
    required this.timestamp,
    this.evaluation,
  });

  final String id;
  final bool isUser;
  final String text;
  final DateTime timestamp;
  final AiTurnEvaluation? evaluation;
}
