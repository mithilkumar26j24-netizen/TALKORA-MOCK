import '../models/scenario.dart';

abstract final class FeedbackAnalyzer {
  static const List<String> _fillerWords = [
    'um',
    'uh',
    'like',
    'basically',
    'literally',
    'sort of',
    'kind of',
    'actually',
    'maybe',
    'just wondering',
  ];

  static const List<String> _empathyMarkers = [
    'appreciate',
    'understand',
    'thank',
    'hear you',
    'makes sense',
    'glad',
    'sorry to hear',
    'feel',
    'perspective',
    'help',
    'together',
    'respect',
  ];

  static const List<String> _blameMarkers = [
    'you always',
    'you never',
    'your fault',
    'whatever',
    'wrong with you',
    'calm down',
  ];

  static const List<String> _assertiveMarkers = [
    "i'd like",
    'i would like',
    'i recommend',
    'i suggest',
    'here is',
    "here's",
    'let us',
    "let's",
    'my goal',
    'i noticed',
    'i appreciate',
    'could we',
    'what works',
  ];

  static CommunicationFeedback analyzeReply(String rawText) {
    final text = rawText.trim();
    final lower = text.toLowerCase();
    final words = text
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final wordCount = words.length;

    int clarity = 68;
    int empathy = 66;
    int confidence = 70;

    final strengths = <String>[];
    final improvements = <String>[];
    final foundFillers = <String>[];

    // Check length & structure
    if (wordCount >= 8 && wordCount <= 36) {
      clarity += 16;
      confidence += 10;
      strengths.add('Clear, natural length ($wordCount words) that respects the listener\'s time.');
    } else if (wordCount < 6) {
      clarity -= 14;
      empathy -= 6;
      improvements.add('Add a touch more context so your reply feels warm and complete.');
    } else if (wordCount > 45) {
      clarity -= 10;
      improvements.add('Try trimming this into 1–2 tighter sentences so your main point stands out.');
    } else {
      clarity += 8;
    }

    // Check open question to sustain conversation
    final hasQuestion = text.contains('?');
    final hasOpenStarter = RegExp(r'\b(what|how|why|tell me|curious)\b')
        .hasMatch(lower);
    if (hasQuestion && hasOpenStarter) {
      empathy += 12;
      clarity += 6;
      strengths.add('Ends with an open question that keeps the conversation flowing.');
    } else if (hasQuestion) {
      empathy += 6;
      strengths.add('Invites a response by asking a question.');
    } else {
      improvements.add('Consider adding an open question ("What...", "How...") to invite their view.');
    }

    // Check filler / hedging phrases
    for (final filler in _fillerWords) {
      final pattern = filler.contains(' ')
          ? RegExp(RegExp.escape(filler))
          : RegExp('\\b${RegExp.escape(filler)}\\b');
      if (pattern.hasMatch(lower)) {
        foundFillers.add(filler);
      }
    }
    if (foundFillers.isEmpty) {
      confidence += 12;
      clarity += 6;
      strengths.add('Free of filler words or hesitant hedges.');
    } else {
      confidence -= (foundFillers.length * 6).clamp(6, 18);
      clarity -= (foundFillers.length * 3).clamp(3, 9);
      improvements.add(
        'Watch out for hedging phrases (${foundFillers.take(3).join(', ')}) — direct wording sounds more confident.',
      );
    }

    // Empathy markers
    final empathyHits = _empathyMarkers.where(lower.contains).length;
    if (empathyHits >= 2) {
      empathy += 14;
      strengths.add('Strong warmth and validation for the other person.');
    } else if (empathyHits == 1) {
      empathy += 8;
      strengths.add('Includes a polite, empathetic cue.');
    } else {
      improvements.add('Acknowledge their perspective first ("I hear you", "Thanks for sharing") to build rapport.');
    }

    // Accusatory / dismissive markers
    final blameHits = _blameMarkers.where(lower.contains).length;
    if (blameHits > 0) {
      empathy -= 22;
      confidence -= 8;
      improvements.add('Swap blaming phrasing for "I" statements that describe the impact calmly.');
    }

    // Assertive / collaborative framing
    final assertiveHits = _assertiveMarkers.where(lower.contains).length;
    if (assertiveHits >= 1) {
      confidence += 10;
      clarity += 4;
      strengths.add('Uses clear, collaborative "I" or "we" framing.');
    }

    // Punctuation check
    if (text.isNotEmpty &&
        (text.endsWith('.') || text.endsWith('?') || text.endsWith('!'))) {
      clarity += 4;
    }

    clarity = clarity.clamp(35, 98);
    empathy = empathy.clamp(30, 98);
    confidence = confidence.clamp(35, 98);

    final overall = ((clarity + empathy + confidence) / 3).round();
    final summary = overall >= 85
        ? 'Thoughtful, natural phrasing! That balances warmth and clarity really well.'
        : overall >= 72
            ? 'Solid reply with good intent. One small tweak can make it even more engaging.'
            : 'Good draft! Tightening your wording and adding a curious follow-up will elevate it.';

    if (strengths.isEmpty) {
      strengths.add('You jumped in and practiced drafting a reply in your own voice.');
    }
    if (improvements.isEmpty) {
      improvements.add('Great balance! Try reading it aloud once to test your natural pacing.');
    }

    return CommunicationFeedback(
      clarity: clarity,
      empathy: empathy,
      confidence: confidence,
      summary: summary,
      strengths: strengths,
      improvements: improvements,
      detectedFillers: foundFillers,
    );
  }
}
