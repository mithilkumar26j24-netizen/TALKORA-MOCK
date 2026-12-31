import 'package:flutter_test/flutter_test.dart';
import 'package:talkora/services/feedback_analyzer.dart';

void main() {
  group('FeedbackAnalyzer', () {
    test('rewards warm, clear reply with open question and no fillers', () {
      final feedback = FeedbackAnalyzer.analyzeReply(
        'I really appreciate your perspective. What part of the plan feels most important to you?',
      );

      expect(feedback.detectedFillers, isEmpty);
      expect(feedback.overall, greaterThanOrEqualTo(85));
      expect(feedback.empathy, greaterThanOrEqualTo(80));
    });

    test('detects filler words and suggests improvements', () {
      final feedback = FeedbackAnalyzer.analyzeReply(
        'Um maybe we could sort of like talk later',
      );

      expect(feedback.detectedFillers, isNotEmpty);
      expect(feedback.confidence, lessThan(70));
      expect(feedback.improvements, isNotEmpty);
    });

    test('flags blaming language with lower empathy', () {
      final feedback = FeedbackAnalyzer.analyzeReply(
        'You always ignore my ideas and never listen.',
      );

      expect(feedback.empathy, lessThan(60));
    });
  });
}
