import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkora/app.dart';
import 'package:talkora/providers/talkora_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Talkora shell renders navigation destinations', (tester) async {
    final controller = TalkoraController();
    await controller.load();

    await tester.pumpWidget(TalkoraApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Talkora'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Lessons'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);

    controller.dispose();
  });

  testWidgets('User can switch to Lessons and Practice tabs', (tester) async {
    final controller = TalkoraController();
    await controller.load();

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
