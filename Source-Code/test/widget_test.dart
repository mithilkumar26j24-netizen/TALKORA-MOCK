import 'package:flutter_test/flutter_test.dart';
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

  testWidgets('Signed-in user can switch across main navigation tabs',
      (tester) async {
    final controller = TalkoraController();
    await controller.load();
    await controller.continueAsGuest();

    await tester.pumpWidget(TalkoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lessons'));
    await tester.pumpAndSettle();
    expect(find.text('Guided Lessons'), findsOneWidget);

    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();
    expect(find.text('Interactive Practice'), findsOneWidget);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Skill mastery'), findsOneWidget);

    controller.dispose();
  });
}
