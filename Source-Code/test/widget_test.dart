import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkora/app.dart';
import 'package:talkora/providers/talkora_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Welcome screen displays logo, tagline, and Get started button',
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

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Lessons'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);

    controller.dispose();
  });

  testWidgets('Returning user can switch across main navigation tabs',
      (tester) async {
    final controller = TalkoraController();
    await controller.load();
    await controller.completeWelcome();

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
