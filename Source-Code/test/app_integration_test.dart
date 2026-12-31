import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkora/app.dart';
import 'package:talkora/providers/talkora_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('resetProgress clears learning data while preserving profile and onboarding', () async {
    final controller = TalkoraController();
    await controller.load();
    await controller.continueAsGuest();
    await controller.saveProfile(
      name: 'Maya',
      learningLevel: controller.progress.learningLevel,
      interests: const ['Small Talk'],
      communicationGoals: const ['Speak more clearly and concisely'],
    );
    await controller.setThemeMode(ThemeMode.dark);
    await controller.completeLesson(controller.lessons.first);
    await controller.addConversationNote(
      title: 'Keep calm pace',
      content: 'Pause for one beat before replying.',
      category: 'Public Speaking',
    );
    await controller.addCustomPhrase(
      phrase: 'Thanks for walking me through that.',
      context: 'After a meeting',
      category: 'Workplace',
    );

    expect(controller.completedLessonsCount, 1);
    expect(controller.sortedConversationNotes.length, 1);
    expect(controller.progress.savedPhrases.length, 1);
    expect(controller.progress.xp, greaterThan(0));

    await controller.resetProgress();

    // Learning data reset.
    expect(controller.completedLessonsCount, 0);
    expect(controller.progress.xp, 0);
    expect(controller.progress.streakDays, 0);
    expect(controller.learningHistory, isEmpty);
    expect(controller.sortedConversationNotes, isEmpty);
    expect(controller.progress.savedPhrases, isEmpty);

    // Profile, onboarding, and theme preserved.
    expect(controller.progress.hasSeenWelcome, isTrue);
    expect(controller.progress.hasCompletedProfileSetup, isTrue);
    expect(controller.progress.learnerName, 'Maya');
    expect(controller.progress.interests, contains('Small Talk'));
    expect(controller.progress.themeMode, ThemeMode.dark);

    // Persists after reload.
    final reloaded = TalkoraController();
    await reloaded.load();
    expect(reloaded.completedLessonsCount, 0);
    expect(reloaded.progress.learnerName, 'Maya');
    expect(reloaded.progress.hasCompletedProfileSetup, isTrue);

    controller.dispose();
    reloaded.dispose();
  });

  testWidgets('Profile links cleanly to Achievements, History, and Notifications -> Practice',
      (tester) async {
    final controller = TalkoraController();
    await controller.load();
    await controller.continueAsGuest();
    await controller.skipProfileSetup();

    await tester.pumpWidget(TalkoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    // Open Achievements from Profile.
    await tester.scrollUntilVisible(
      find.text('Achievements'),
      220,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Achievements'));
    await tester.pumpAndSettle();
    expect(find.text('Your milestone badges'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Learning history & notes from Profile.
    await tester.tap(find.text('Learning history & notes'));
    await tester.pumpAndSettle();
    expect(find.text('Learning History & Notes'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Notifications from Profile -> Start practice navigates to Practice tab.
    await tester.scrollUntilVisible(
      find.text('Reminders & notifications'),
      -200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Reminders & notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Notifications & Reminders'), findsOneWidget);

    await tester.tap(find.text('Start practice'));
    await tester.pumpAndSettle();
    expect(find.text('Interactive Practice'), findsOneWidget);

    controller.dispose();
  });
}
