import 'daily_topic.dart';
import 'lesson.dart';
import 'scenario.dart';

enum SearchFilter {
  all('All'),
  lessons('Lessons'),
  topics('Daily Topics'),
  roleplays('Roleplays');

  const SearchFilter(this.label);

  final String label;
}

class TalkoraSearchResults {
  const TalkoraSearchResults({
    this.lessons = const [],
    this.dailyTopics = const [],
    this.scenarios = const [],
  });

  final List<Lesson> lessons;
  final List<DailyConversationTopic> dailyTopics;
  final List<RoleplayScenario> scenarios;

  int get totalCount => lessons.length + dailyTopics.length + scenarios.length;
  bool get isEmpty => totalCount == 0;
}
