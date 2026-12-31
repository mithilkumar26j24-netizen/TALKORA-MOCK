import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkora/providers/talkora_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Real-life roleplay scenarios', () {
    test('includes meeting a new person, talking to a teacher, interview, and colleagues', () async {
      final controller = TalkoraController();
      await controller.load();

      final ids = controller.scenarios.map((s) => s.id).toSet();
      expect(controller.scenarios.length, 11);
      expect(ids, contains('meeting_new_person'));
      expect(ids, contains('talking_to_teacher'));
      expect(ids, contains('attending_interview_behavioral'));
      expect(ids, contains('speaking_with_colleagues'));

      controller.dispose();
    });

    test('every scenario has unique IDs, valid nextNodeIds, and scored options', () async {
      final controller = TalkoraController();
      await controller.load();

      final seenIds = <String>{};
      for (final scenario in controller.scenarios) {
        expect(seenIds.add(scenario.id), isTrue, reason: 'Duplicate ID ${scenario.id}');
        expect(scenario.nodes.length, greaterThanOrEqualTo(2));

        final nodeIds = scenario.nodes.map((n) => n.id).toSet();
        for (final node in scenario.nodes) {
          expect(node.options.length, 3);
          for (final option in node.options) {
            expect(option.clarityScore, inInclusiveRange(0, 100));
            expect(option.empathyScore, inInclusiveRange(0, 100));
            expect(option.confidenceScore, inInclusiveRange(0, 100));
            if (option.nextNodeId != null) {
              expect(
                nodeIds,
                contains(option.nextNodeId),
                reason: '${scenario.id}.${node.id} points to unknown ${option.nextNodeId}',
              );
            }
          }
        }
      }

      controller.dispose();
    });

    test('search finds all four new real-life scenarios', () async {
      final controller = TalkoraController();
      await controller.load();

      expect(
        controller.searchContent('meeting someone new').scenarios.map((s) => s.id),
        contains('meeting_new_person'),
      );
      expect(
        controller.searchContent('teacher').scenarios.map((s) => s.id),
        contains('talking_to_teacher'),
      );
      expect(
        controller.searchContent('team challenge').scenarios.map((s) => s.id),
        contains('attending_interview_behavioral'),
      );
      expect(
        controller.searchContent('colleagues').scenarios.map((s) => s.id),
        contains('speaking_with_colleagues'),
      );

      controller.dispose();
    });
  });
}
