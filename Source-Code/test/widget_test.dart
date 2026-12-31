import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkora/app.dart';
import 'package:talkora/providers/talkora_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'Welcome screen transitions to Login with email, password, forgot password, and Google',
      (tester) async {
    final controller = TalkoraController();
    await controller.load();

    await tester.pumpWidget(TalkoraApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Talkora'), findsOneWidget);
    expect(find.text('Learn. Speak. Connect.'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Sign up'), findsOneWidget);

    await tester.ensureVisible(find.text('Sign up'));
    await tester.tap(find.text('Sign up'));
    await tester.pumpAndSettle();

    expect(find.text('Join Talkora'), findsOneWidget);
    expect(find.text('Sign up with Google'), findsOneWidget);

    controller.dispose();
  });

  testWidgets('Profile setup saves name, level, interests, and goals',
      (tester) async {
    final controller = TalkoraController();
    await controller.load();
    await controller.continueAsGuest();

    await tester.pumpWidget(TalkoraApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Personalize Talkora'), findsOneWidget);
    expect(find.text('Choose your learning level'), findsOneWidget);
    expect(find.text('Pick your interests'), findsOneWidget);
    expect(find.text('Set your communication goals'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Maya');
    await tester.ensureVisible(find.text('Intermediate'));
    await tester.tap(find.text('Intermediate'));
    await tester.ensureVisible(find.text('Small Talk'));
    await tester.tap(find.text('Small Talk'));
    await tester.ensureVisible(find.text('Speak more clearly and concisely'));
    await tester.tap(find.text('Speak more clearly and concisely'));
    await tester.tap(find.text('Continue to Talkora'));
    await tester.pumpAndSettle();

    expect(find.text('Learn'), findsOneWidget);
    expect(controller.progress.learnerName, 'Maya');
    expect(controller.progress.interests, contains('Small Talk'));
    expect(
      controller.progress.communicationGoals,
      contains('Speak more clearly and concisely'),
    );

    controller.dispose();
  });

  testWidgets('Bottom navigation switches across all five sections',
      (tester) async {
    final controller = TalkoraController();
    await controller.load();
    await controller.continueAsGuest();
    await controller.skipProfileSetup();

    await tester.pumpWidget(TalkoraApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Learn'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    expect(find.text('Daily learning goal'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Learning progress'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Learning progress'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Recommended conversation topics'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Recommended conversation topics'), findsOneWidget);

    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsWidgets);

    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();
    expect(find.text('Interactive Practice'), findsOneWidget);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Overall journey'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Skill mastery'),
      260,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Skill mastery'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Your learning focus'), findsOneWidget);
    expect(find.text('Preferences'), findsOneWidget);

    controller.dispose();
  });

  testWidgets('Daily conversation section opens and completes today topic',
      (tester) async {
    final controller = TalkoraController();
    await controller.load();
    await controller.continueAsGuest();
    await controller.skipProfileSetup();

    await tester.pumpWidget(TalkoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Daily conversation'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Daily conversation'), findsOneWidget);
    expect(find.text('NEW TODAY'), findsOneWidget);

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Daily Conversation'), findsOneWidget);
    expect(find.text('TOPIC OF THE DAY'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Practice your answer'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
      find.byType(TextField),
      'I really appreciated a smooth project handoff this week. What went well for you lately?',
    );
    await tester.ensureVisible(find.text('Analyze & complete'));
    await tester.tap(find.text('Analyze & complete'));
    await tester.pumpAndSettle();

    expect(controller.isTodayDailyTopicCompleted, isTrue);
    expect(find.text('Completed'), findsOneWidget);

    controller.dispose();
  });

  testWidgets('Conversation categories grid opens Education category hub',
      (tester) async {
    final controller = TalkoraController();
    await controller.load();
    await controller.continueAsGuest();
    await controller.skipProfileSetup();

    await tester.pumpWidget(TalkoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Conversation categories'),
      260,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Conversation categories'), findsOneWidget);
    expect(find.text('Daily Life'), findsWidgets);
    expect(find.text('Education'), findsWidgets);
    expect(find.text('Workplace'), findsWidgets);
    expect(find.text('Interviews'), findsWidgets);
    expect(find.text('Social Situations'), findsWidgets);
    expect(find.text('Public Speaking'), findsWidgets);

    final educationCard = find.text('Education').last;
    await tester.ensureVisible(educationCard);
    await tester.tap(educationCard);
    await tester.pumpAndSettle();

    expect(
      find.text('Speaking Up in Class & Study Groups'),
      findsOneWidget,
    );
    expect(
      find.text('Visiting Professor Office Hours'),
      findsOneWidget,
    );

    controller.dispose();
  });

  testWidgets('Search screen searches conversation topics and lessons',
      (tester) async {
    final controller = TalkoraController();
    await controller.load();
    await controller.continueAsGuest();
    await controller.skipProfileSetup();

    await tester.pumpWidget(TalkoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search conversation topics & lessons...'));
    await tester.pumpAndSettle();

    expect(find.text('Try searching for'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'feedback');
    await tester.pumpAndSettle();

    expect(find.text('Giving Feedback People Actually Hear'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Asking for Better Feedback'),
      180,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Asking for Better Feedback'), findsOneWidget);

    await tester.tap(find.text('Asking for Better Feedback'));
    await tester.pumpAndSettle();

    expect(find.text('Asking for Better Feedback'), findsWidgets);

    controller.dispose();
  });

  testWidgets('Learn section displays all three structured learning tracks',
      (tester) async {
    final controller = TalkoraController();
    await controller.load();
    await controller.continueAsGuest();
    await controller.skipProfileSetup();

    await tester.pumpWidget(TalkoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();

    expect(find.text('Learning Tracks'), findsOneWidget);
    expect(find.text('Browse All'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Communication Skills'),
      220,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Communication Skills'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Conversation Techniques'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Conversation Techniques'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Speaking Confidently'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Speaking Confidently'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Eliminating Filler Words & Hedging'),
      180,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Eliminating Filler Words & Hedging'), findsOneWidget);

    await tester.tap(find.text('Browse All'));
    await tester.pumpAndSettle();
    expect(find.text('All tracks'), findsOneWidget);
    expect(find.text('All levels'), findsOneWidget);

    controller.dispose();
  });

  testWidgets('Beginner essentials section displays starter lessons and opens greetings',
      (tester) async {
    final controller = TalkoraController();
    await controller.load();
    await controller.continueAsGuest();
    await controller.skipProfileSetup();

    await tester.pumpWidget(TalkoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Beginner essentials'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Beginner essentials'), findsOneWidget);
    expect(find.text('Greetings'), findsOneWidget);
    expect(find.text('Self-Intro'), findsOneWidget);
    expect(find.text('Asking Questions'), findsOneWidget);
    expect(find.text('Everyday Chat'), findsOneWidget);

    await tester.ensureVisible(find.text('Greetings'));
    await tester.tap(find.text('Greetings'));
    await tester.pumpAndSettle();

    expect(find.text('Match Your Greeting to the Moment'), findsOneWidget);

    controller.dispose();
  });

  testWidgets('Intermediate builders section displays four lessons and opens opinions',
      (tester) async {
    final controller = TalkoraController();
    await controller.load();
    await controller.continueAsGuest();
    await controller.skipProfileSetup();

    await tester.pumpWidget(TalkoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Intermediate builders'),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Intermediate builders'), findsOneWidget);
    expect(find.text('Opinions'), findsOneWidget);
    expect(find.text('Flow'), findsOneWidget);
    expect(find.text('Storytelling'), findsOneWidget);
    expect(find.text('Topic Range'), findsOneWidget);

    await tester.ensureVisible(find.text('Opinions'));
    await tester.tap(find.text('Opinions'));
    await tester.pumpAndSettle();

    expect(find.text('Use the View–Reason–Invitation Pattern'), findsOneWidget);

    controller.dispose();
  });

  testWidgets('Advanced mastery section displays four lessons and opens debates',
      (tester) async {
    final controller = TalkoraController();
    await controller.load();
    await controller.continueAsGuest();
    await controller.skipProfileSetup();

    await tester.pumpWidget(TalkoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Advanced mastery'),
      260,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Advanced mastery'), findsOneWidget);
    expect(find.text('Professional'), findsOneWidget);
    expect(find.text('Presentations'), findsOneWidget);
    expect(find.text('Debates'), findsOneWidget);
    expect(find.text('Group Talks'), findsOneWidget);

    await tester.ensureVisible(find.text('Debates'));
    await tester.tap(find.text('Debates'));
    await tester.pumpAndSettle();

    expect(find.text('Steelman the Opposing View First'), findsOneWidget);

    controller.dispose();
  });

  testWidgets('Lesson detail displays example conversation with notes and phrases',
      (tester) async {
    final controller = TalkoraController();
    await controller.load();
    await controller.continueAsGuest();
    await controller.skipProfileSetup();

    await tester.pumpWidget(TalkoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Greetings'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Greetings'));
    await tester.tap(find.text('Greetings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Next step'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Example conversation'));
    await tester.pumpAndSettle();

    expect(find.text('EXAMPLE CONVERSATION'), findsOneWidget);
    expect(find.text('See it in action'), findsOneWidget);
    expect(find.text('Hide notes'), findsOneWidget);
    expect(find.text('Zoe'), findsWidgets);
    expect(find.text('Ravi'), findsWidgets);

    await tester.tap(find.text('Hide notes'));
    await tester.pumpAndSettle();
    expect(find.text('Show notes'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Useful phrases from this conversation'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('Useful phrases from this conversation'),
      findsOneWidget,
    );

    controller.dispose();
  });

  testWidgets('Guided conversation practice walks through questions and samples',
      (tester) async {
    final controller = TalkoraController();
    await controller.load();
    await controller.continueAsGuest();
    await controller.skipProfileSetup();

    await tester.pumpWidget(TalkoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();

    expect(find.text('Guided'), findsOneWidget);
    await tester.tap(find.text('Guided'));
    await tester.pumpAndSettle();

    expect(find.text('Guided Q&A Practice'), findsOneWidget);
    await tester.tap(find.text('Meeting Someone New'));
    await tester.pumpAndSettle();

    expect(find.text('Guided tip'), findsOneWidget);
    expect(find.text('Quick sentence starters'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Sample responses'),
      220,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Sample responses'), findsOneWidget);
    expect(find.text('Use as draft'), findsWidgets);

    await tester.ensureVisible(find.text('Use as draft').first);
    await tester.tap(find.text('Use as draft').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Next question'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next question'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish practice'));
    await tester.pumpAndSettle();

    expect(find.text('Guided practice complete'), findsOneWidget);
    expect(controller.isGuidedCompleted('guided_first_meeting'), isTrue);

    controller.dispose();
  });

  testWidgets('Practice roleplays display real-life scenarios and open teacher chat',
      (tester) async {
    final controller = TalkoraController();
    await controller.load();
    await controller.continueAsGuest();
    await controller.skipProfileSetup();

    await tester.pumpWidget(TalkoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();

    expect(find.text('Real-life roleplay scenarios'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Talking to a Teacher About Feedback'),
      260,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Talking to a Teacher About Feedback'), findsOneWidget);

    await tester.ensureVisible(find.text('Talking to a Teacher About Feedback'));
    await tester.tap(find.text('Talking to a Teacher About Feedback'));
    await tester.pumpAndSettle();

    expect(find.text('Ms. Alvarez'), findsWidgets);

    controller.dispose();
  });

  testWidgets('Q&A activity accepts an answer and displays helpful feedback',
      (tester) async {
    final controller = TalkoraController();
    await controller.load();
    await controller.continueAsGuest();
    await controller.skipProfileSetup();

    await tester.pumpWidget(TalkoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();

    expect(find.text('Q&A'), findsOneWidget);
    await tester.tap(find.text('Q&A'));
    await tester.pumpAndSettle();

    expect(find.text('Answer & Get Feedback'), findsOneWidget);
    await tester.tap(find.text('Start Q&A session'));
    await tester.pumpAndSettle();

    expect(find.text('SITUATION'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField),
      'Good morning! The flowers in the lobby look so bright today. Have you lived here long?',
    );
    await tester.tap(find.text('Submit & get feedback'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Sample strong answer'),
      220,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Sample strong answer'), findsOneWidget);
    expect(controller.completedQaCount, 1);

    controller.dispose();
  });

  testWidgets('AI conversation partner chats on selected topic with suggestions',
      (tester) async {
    final controller = TalkoraController();
    await controller.load();
    await controller.continueAsGuest();
    await controller.skipProfileSetup();

    await tester.pumpWidget(TalkoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();

    expect(find.text('AI Conversation Partner'), findsOneWidget);
    await tester.tap(find.text('AI Conversation Partner'));
    await tester.pumpAndSettle();

    expect(find.text('Practice freely on any topic'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Everyday Small Talk & Greetings'),
      220,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Everyday Small Talk & Greetings'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField),
      'um my week was maybe kind of busy, how are you?',
    );
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();

    expect(find.text('Try saying instead'), findsOneWidget);

    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();

    expect(find.text('Session Summary'), findsOneWidget);
    expect(controller.practiceSessionsCount, 1);

    controller.dispose();
  });

  testWidgets('Speaking challenges screen tracks daily and weekly challenges',
      (tester) async {
    final controller = TalkoraController();
    await controller.load();
    await controller.continueAsGuest();
    await controller.skipProfileSetup();

    await tester.pumpWidget(TalkoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('SPEAKING CHALLENGES'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('SPEAKING CHALLENGES'));
    await tester.pumpAndSettle();

    expect(find.text('Speaking Challenges'), findsOneWidget);
    expect(find.text('Daily challenge'), findsOneWidget);
    expect(find.text('Weekly challenges'), findsOneWidget);

    final logButton = find.text('Log progress (+1)').first;
    await tester.scrollUntilVisible(
      logButton,
      220,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(logButton);
    await tester.pumpAndSettle();

    expect(controller.progress.xp, greaterThan(0));

    controller.dispose();
  });

  testWidgets('Progress dashboard displays lessons, activities, sessions, and achievements',
      (tester) async {
    final controller = TalkoraController();
    await controller.load();
    await controller.continueAsGuest();
    await controller.skipProfileSetup();

    await tester.pumpWidget(TalkoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();

    expect(find.text('Progress Dashboard'), findsOneWidget);
    expect(find.text('Completed lessons'), findsOneWidget);
    expect(find.text('Completed activities'), findsOneWidget);
    expect(find.text('Practice sessions'), findsOneWidget);
    expect(find.text('Achievements'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Activity breakdown'),
      220,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Activity breakdown'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Learning achievements'),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Learning achievements'), findsOneWidget);
    expect(find.text('First Lesson'), findsOneWidget);

    controller.dispose();
  });

  testWidgets('Learning history and notes screen saves and pins a conversation note',
      (tester) async {
    final controller = TalkoraController();
    await controller.load();
    await controller.completeLesson(controller.lessons.first);
    await controller.continueAsGuest();
    await controller.skipProfileSetup();

    await tester.pumpWidget(TalkoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Learning history & notes'),
      220,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Learning history & notes'));
    await tester.pumpAndSettle();

    expect(find.text('Learning History & Notes'), findsOneWidget);
    expect(find.text(controller.lessons.first.title), findsOneWidget);

    await tester.tap(find.textContaining('Notes ('));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add note'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'Great opener',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Notes & takeaways'),
      'Ask what surprised them most.',
    );
    await tester.tap(find.text('Save note'));
    await tester.pumpAndSettle();

    expect(find.text('Great opener'), findsOneWidget);
    expect(controller.sortedConversationNotes.length, 1);

    await tester.tap(find.byTooltip('Pin note'));
    await tester.pumpAndSettle();
    expect(controller.sortedConversationNotes.first.isPinned, isTrue);

    controller.dispose();
  });

  testWidgets('Achievements gallery filters badges by category and shows detail sheet',
      (tester) async {
    final controller = TalkoraController();
    await controller.load();
    await controller.continueAsGuest();
    await controller.skipProfileSetup();

    await tester.pumpWidget(TalkoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Learning achievements'),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('View all'));
    await tester.pumpAndSettle();

    expect(find.text('Achievements'), findsWidgets);
    expect(find.text('Your milestone badges'), findsOneWidget);

    await tester.tap(find.text('Streaks'));
    await tester.pumpAndSettle();
    expect(find.text('Streak Starter'), findsOneWidget);
    expect(find.text('Weekly Rhythm'), findsOneWidget);
    expect(find.text('Two-Week Habit'), findsOneWidget);

    await tester.tap(find.text('Challenges'));
    await tester.pumpAndSettle();
    expect(find.text('Challenge Taker'), findsOneWidget);
    expect(find.text('Challenge Champion'), findsOneWidget);

    await tester.tap(find.text('Challenge Taker'));
    await tester.pumpAndSettle();
    expect(
      find.text('0 of 1 completed · 1 more to unlock'),
      findsOneWidget,
    );

    controller.dispose();
  });

  testWidgets('Notifications screen displays reminders and marks all read',
      (tester) async {
    final controller = TalkoraController();
    await controller.load();
    await controller.continueAsGuest();
    await controller.skipProfileSetup();

    await tester.pumpWidget(TalkoraApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Notifications and reminders'), findsOneWidget);
    await tester.tap(find.byTooltip('Notifications and reminders'));
    await tester.pumpAndSettle();

    expect(find.text('Notifications & Reminders'), findsOneWidget);
    expect(find.text('Daily practice reminder'), findsOneWidget);
    expect(find.text('New conversation topic ready'), findsOneWidget);
    expect(find.text('Unfinished lesson'), findsOneWidget);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(controller.unreadRemindersCount, 0);
    expect(find.text('All caught up!'), findsOneWidget);

    controller.dispose();
  });
}
