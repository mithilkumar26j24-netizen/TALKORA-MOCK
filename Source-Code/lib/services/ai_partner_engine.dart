import '../models/ai_partner.dart';
import '../models/scenario.dart';
import '../services/feedback_analyzer.dart';

abstract final class AiPartnerEngine {
  static AiTurnEvaluation evaluateUserMessage({
    required String userText,
    required AiPartnerTopic topic,
    required PartnerStyle style,
  }) {
    final feedback = FeedbackAnalyzer.analyzeReply(userText);
    final suggestedRewrite = _buildSuggestedRewrite(userText, topic, feedback.detectedFillers);
    final quickTip = _buildQuickTip(feedback, style, userText);

    return AiTurnEvaluation(
      feedback: feedback,
      suggestedRewrite: suggestedRewrite,
      quickTip: quickTip,
    );
  }

  static String generatePartnerReply({
    required String userText,
    required AiPartnerTopic topic,
    required PartnerStyle style,
    required int turnIndex,
  }) {
    final lower = userText.toLowerCase();
    final wordCount = userText
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;

    final pool = topic.followUpPool;
    final followUp = pool.isEmpty
        ? 'What is one more detail you would like to share about that?'
        : pool[turnIndex % pool.length];

    final lead = switch (style) {
      PartnerStyle.supportive => _supportiveLead(lower, wordCount),
      PartnerStyle.coach => _coachLead(lower, wordCount),
      PartnerStyle.curious => _curiousLead(lower, wordCount),
    };

    return '$lead $followUp';
  }

  static List<String> replySuggestions({
    required AiPartnerTopic topic,
    required int turnIndex,
  }) {
    if (turnIndex == 0 && topic.starterSuggestions.isNotEmpty) {
      return topic.starterSuggestions;
    }
    return [
      'One concrete example of what I mean is... What has been your experience with that?',
      'That is a fair point — from my side, what matters most is... How do you see it?',
      'Thanks for asking! In short, my next step would be... Does that sound clear?',
    ];
  }

  static String _supportiveLead(String lower, int wordCount) {
    if (wordCount < 6) {
      return 'Thanks for jumping in — you can always add one more sentence of context if you like.';
    }
    if (lower.contains('?')) {
      return 'I really like how naturally you asked a question back!';
    }
    if (lower.contains('feel') ||
        lower.contains('stress') ||
        lower.contains('overwhelm') ||
        lower.contains('sorry')) {
      return 'I appreciate your honesty and warmth there.';
    }
    return 'That came across really thoughtfully and clearly.';
  }

  static String _coachLead(String lower, int wordCount) {
    if (wordCount < 6) {
      return 'Quick push: try giving a fuller 1–2 sentence answer with one concrete reason.';
    }
    if (wordCount > 45) {
      return 'Good ideas — tighten it to two crisp sentences next turn for sharper impact.';
    }
    if (lower.contains('?')) {
      return 'Strong move keeping the conversation two-way with that question.';
    }
    return 'Solid structure — clear main point.';
  }

  static String _curiousLead(String lower, int wordCount) {
    if (lower.contains('because') || lower.contains('reason')) {
      return 'Oh, I like how clearly you explained your reasoning!';
    }
    if (lower.contains('?')) {
      return 'Great question — I appreciate how engaging you keep this!';
    }
    if (wordCount < 6) {
      return 'Tell me a little more — I am curious about the story behind that.';
    }
    return 'That gives me a great picture of your perspective.';
  }

  static String _buildSuggestedRewrite(
    String rawText,
    AiPartnerTopic topic,
    List<String> detectedFillers,
  ) {
    var cleaned = rawText.trim();
    if (cleaned.isEmpty ||
        cleaned.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length < 6) {
      if (topic.sampleRewrites.isNotEmpty) {
        return topic.sampleRewrites.first;
      }
    }

    // Remove detected hedging/filler phrases gracefully.
    for (final filler in detectedFillers) {
      final regex = RegExp(
        '\\b${RegExp.escape(filler)}\\b\\s*,?\\s*',
        caseSensitive: false,
      );
      cleaned = cleaned.replaceAll(regex, '');
    }

    cleaned = cleaned.replaceAll(RegExp(r'\s{2,}'), ' ').trim();
    cleaned = cleaned.replaceAll(RegExp(r'^[,.\-–—]+\s*'), '');

    if (cleaned.isEmpty) {
      return topic.sampleRewrites.isNotEmpty
          ? topic.sampleRewrites.first
          : rawText.trim();
    }

    // Capitalize first letter cleanly.
    cleaned = cleaned[0].toUpperCase() + cleaned.substring(1);

    // Ensure clean ending punctuation.
    if (!RegExp(r'[.!?]$').hasMatch(cleaned)) {
      cleaned = '$cleaned.';
    }

    // If user didn't include a question, suggest adding a gentle two-way prompt.
    if (!cleaned.contains('?') && topic.sampleRewrites.isNotEmpty) {
      final lower = cleaned.toLowerCase();
      final unchanged = lower == rawText.trim().toLowerCase();
      if (unchanged && topic.sampleRewrites.length > 1) {
        return topic.sampleRewrites.last;
      }
      return '$cleaned What is your perspective on that?';
    }

    return cleaned;
  }

  static String _buildQuickTip(
    CommunicationFeedback feedback,
    PartnerStyle style,
    String userText,
  ) {
    final fillers = feedback.detectedFillers;
    final overall = feedback.overall;
    final wordCount = userText
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;

    if (fillers.isNotEmpty) {
      final preview = fillers.take(2).map((e) => '"$e"').join(', ');
      return 'Trim hedging words like $preview to sound calmer and more confident.';
    }
    if (wordCount < 6) {
      return 'Add one specific detail or reason so your reply feels warm and complete.';
    }
    if (!userText.contains('?')) {
      return 'Try ending with an open question ("What...", "How...") to invite a reply.';
    }
    if (overall >= 88) {
      return style == PartnerStyle.coach
          ? 'Sharp balance of clarity, warmth, and forward momentum. Keep this rhythm!'
          : 'Wonderful reply — warm, direct, and easy for your partner to build on.';
    }
    return feedback.improvements.isNotEmpty
        ? feedback.improvements.first
        : 'Nice draft! Say it aloud once to test your natural pacing.';
  }
}
