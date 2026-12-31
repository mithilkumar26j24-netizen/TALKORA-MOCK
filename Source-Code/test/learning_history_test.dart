import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkora/models/learning_history.dart';
import 'package:talkora/models/progress.dart';
import 'package:talkora/providers/talkora_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Learning history & conversation notes', () {
    test('automatically records completed lessons, practices, activities, and challenges', () async {
      final controller = TalkoraController();
      await controller.load();

      await controller.completeLesson(controller.lessons.first);
      await controller.completeDrill(controller.drills.first, correct: true);
      await controller.completeGuidedConversation(
        controller.guidedConversations.first,
      );
      await controller.submitQaAnswer(
        question: controller.qaQuestions.first,
        answer: 'Good morning! How is your week going so far?',
        overallScore: 86,
      );
      await controller.completeDailyTopic(
        topic: controller.todayDailyTopic,
        userResponse: 'One highlight was finishing early. What about you?',
        overallScore: 90,
      );
      await controller.recordAiPartnerSession(
        topic: controller.aiPartnerTopics.first,
        turnsCompleted: 2,
        clarityScore: 88,
        empathyScore: 86,
        confidenceScore: 84,
      );
      final singleDaily = controller.dailyChallenges.firstWhere(
        (c) => c.targetCount == 1,
      );
      await controller.logChallengeStep(singleDaily);

      final history = controller.learningHistory;
      expect(history.length, 7);
      expect(
        history.map((e) => e.type).toSet(),
        {
          HistoryEntryType.lesson,
          HistoryEntryType.practice,
          HistoryEntryType.activity,
          HistoryEntryType.challenge,
        },
      );

      // Removing a single history entry works cleanly.
      final firstId = history.first.id;
      await controller.removeHistoryItem(firstId);
      expect(controller.learningHistory.length, 6);

      // Persists across reload.
      final reloaded = TalkoraController();
      await reloaded.load();
      expect(reloaded.learningHistory.length, 6);

      controller.dispose();
      reloaded.dispose();
    });

    test('supports creating, editing, pinning, deleting, and persisting conversation notes', () async {
      final controller = TalkoraController();
      await controller.load();

      await controller.addConversationNote(
        title: 'Coffee chat note',
        content: 'Ask about weekend highlights instead of yes/no.',
        category: 'Daily Life',
      );
      await controller.addConversationNote(
        title: 'Interview takeaway',
        content: 'Keep setup under 15 seconds and highlight my action.',
        category: 'Interviews',
      );
      expect(controller.sortedConversationNotes.length, 2);

      // Pin the older note so it moves to the top.
      final coffeeNote = controller.sortedConversationNotes
          .firstWhere((n) => n.title == 'Coffee chat note');
      await controller.togglePinConversationNote(coffeeNote.id);
      expect(controller.sortedConversationNotes.first.id, coffeeNote.id);
      expect(controller.sortedConversationNotes.first.isPinned, isTrue);

      // Update the note.
      await controller.updateConversationNote(
        id: coffeeNote.id,
        title: 'Updated coffee note',
        content: 'Use Notice-Share-Ask with neighbors.',
        category: 'Social Situations',
      );
      expect(controller.sortedConversationNotes.first.title, 'Updated coffee note');
      expect(controller.sortedConversationNotes.first.category, 'Social Situations');

      // Reload verifies persistence.
      final reloaded = TalkoraController();
      await reloaded.load();
      expect(reloaded.sortedConversationNotes.length, 2);
      expect(reloaded.sortedConversationNotes.first.title, 'Updated coffee note');
      expect(reloaded.sortedConversationNotes.first.isPinned, isTrue);

      await reloaded.removeConversationNote(coffeeNote.id);
      expect(reloaded.sortedConversationNotes.length, 1);

      controller.dispose();
      reloaded.dispose();
    });

    test('TalkoraProgress.fromJson defaults missing history and notes lists', () {
      final legacy = TalkoraProgress.fromJson({'learnerName': 'Sam'});
      expect(legacy.learningHistory, isEmpty);
      expect(legacy.conversationNotes, isEmpty);
    });
  });
}
