import 'package:material_ui/material_ui.dart';

import '../models/daily_topic.dart';
import '../models/lesson.dart';
import '../models/scenario.dart';
import '../providers/talkora_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/motion.dart';
import '../widgets/progress_ring.dart';
import '../widgets/section_header.dart';
import 'daily_topic_screen.dart';
import 'lesson_detail_screen.dart';
import 'quick_drill_screen.dart';
import 'roleplay_screen.dart';

class CategoryDetailScreen extends StatelessWidget {
  const CategoryDetailScreen({
    super.key,
    required this.controller,
    required this.category,
  });

  final TalkoraController controller;
  final LessonCategory category;

  void _openLesson(BuildContext context, Lesson lesson) {
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        LessonDetailScreen(
          controller: controller,
          lesson: lesson,
        ),
      ),
    );
  }

  void _openScenario(BuildContext context, RoleplayScenario scenario) {
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        RoleplayScreen(
          controller: controller,
          scenario: scenario,
        ),
      ),
    );
  }

  void _openDrills(BuildContext context, List<DrillItem> drills) {
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        QuickDrillScreen(
          controller: controller,
          title: '${category.label} Drills',
          drills: drills,
        ),
      ),
    );
  }

  void _openDailyTopic(BuildContext context, DailyConversationTopic topic) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    var topicDate = today;
    for (var offset = 0; offset < controller.dailyTopics.length; offset++) {
      final candidate = DateTime(today.year, today.month, today.day - offset);
      if (controller.dailyTopicForDate(candidate).id == topic.id) {
        topicDate = candidate;
        break;
      }
    }
    final isToday =
        Formatters.dateKey(topicDate) == Formatters.dateKey(today);
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        DailyTopicScreen(
          controller: controller,
          topic: topic,
          topicDate: topicDate,
          isToday: isToday,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final catLessons = controller.lessonsInCategory(category);
        final catScenarios = controller.scenariosInCategory(category);
        final catDrills = controller.drillsInCategory(category);
        final catTopics = controller.dailyTopicsInCategory(category);
        final mastery = controller.categoryMastery(category);
        final masteryPct = (mastery * 100).round();
        final masteredDrills = catDrills
            .where((drill) => controller.isDrillCompleted(drill.id))
            .length;
        final doneLessons = catLessons
            .where((lesson) => controller.isLessonCompleted(lesson.id))
            .length;

        return Scaffold(
          appBar: AppBar(
            title: Text(category.label),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
            children: [
              // Category Hero Card
              FadeSlideIn(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: category.color.withValues(alpha: isDark ? 0.18 : 0.09),
                    borderRadius: BorderRadius.circular(AppRadii.xxl - 4),
                    border: Border.all(
                      color: category.color.withValues(
                        alpha: isDark ? 0.34 : 0.22,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: category.color.withValues(
                                alpha: isDark ? 0.28 : 0.16,
                              ),
                              borderRadius: BorderRadius.circular(AppRadii.md),
                            ),
                            child: Icon(
                              category.icon,
                              size: 24,
                              color: category.color,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  category.label,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  category.description,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    height: 1.38,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          ProgressRing(
                            progress: mastery,
                            label: '$masteryPct%',
                            sublabel: 'mastery',
                            color: category.color,
                            size: 68,
                            strokeWidth: 6,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _CountPill(
                            icon: Icons.menu_book_outlined,
                            label:
                                '${catLessons.length} ${catLessons.length == 1 ? 'lesson' : 'lessons'}',
                            color: category.color,
                          ),
                          _CountPill(
                            icon: Icons.forum_outlined,
                            label:
                                '${catScenarios.length} ${catScenarios.length == 1 ? 'roleplay' : 'roleplays'}',
                            color: category.color,
                          ),
                          _CountPill(
                            icon: Icons.bolt_outlined,
                            label:
                                '${catDrills.length} ${catDrills.length == 1 ? 'drill' : 'drills'}',
                            color: category.color,
                          ),
                          _CountPill(
                            icon: Icons.today_outlined,
                            label:
                                '${catTopics.length} ${catTopics.length == 1 ? 'topic' : 'topics'}',
                            color: category.color,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              if (catLessons.isNotEmpty) ...[
                const SizedBox(height: 24),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 50),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(
                        title: 'Guided lessons',
                        subtitle: '$doneLessons of ${catLessons.length} completed',
                      ),
                      const SizedBox(height: 12),
                      ...catLessons.map((lesson) {
                        final completed =
                            controller.isLessonCompleted(lesson.id);
                        final bookmarked =
                            controller.isLessonBookmarked(lesson.id);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: PressableCard(
                            onTap: () => _openLesson(context, lesson),
                            padding: const EdgeInsets.all(15),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      '${lesson.difficulty.label} · ${Formatters.minutesLabel(lesson.durationMinutes)}',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                    const Spacer(),
                                    if (completed)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.success.withValues(
                                            alpha: isDark ? 0.2 : 0.11,
                                          ),
                                          borderRadius: AppRadii.pillRadius,
                                        ),
                                        child: const Text(
                                          'Done',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.success,
                                          ),
                                        ),
                                      ),
                                    IconButton(
                                      onPressed: () => controller
                                          .toggleLessonBookmark(lesson.id),
                                      icon: Icon(
                                        bookmarked
                                            ? Icons.bookmark_rounded
                                            : Icons.bookmark_border_rounded,
                                        size: 19,
                                        color: bookmarked
                                            ? colors.primary
                                            : colors.onSurfaceVariant,
                                      ),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  ],
                                ),
                                Text(
                                  lesson.title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  lesson.subtitle,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  '+${lesson.xpReward} XP · ${lesson.steps.length} steps + check',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: isDark
                                        ? AppColors.accentGoldLight
                                        : AppColors.accentGold,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],

              if (catScenarios.isNotEmpty) ...[
                const SizedBox(height: 20),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 90),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(
                        title: 'Roleplay scenarios',
                        subtitle: 'Practice real conversations with instant coaching',
                      ),
                      const SizedBox(height: 12),
                      ...catScenarios.map((scenario) {
                        final attempts = controller.progress.sessionHistory
                            .where((s) => s.scenarioId == scenario.id)
                            .toList();
                        final bestScore = attempts.isEmpty
                            ? null
                            : attempts
                                .map((e) => e.overallScore)
                                .reduce((a, b) => a > b ? a : b);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: PressableCard(
                            onTap: () => _openScenario(context, scenario),
                            padding: const EdgeInsets.all(15),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 13,
                                      backgroundColor: category.color
                                          .withValues(alpha: isDark ? 0.24 : 0.14),
                                      child: Text(
                                        scenario.partnerName[0],
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: category.color,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '${scenario.partnerName} · ${scenario.setting}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style:
                                            theme.textTheme.labelSmall?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                    if (bestScore != null)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: category.color
                                              .withValues(alpha: 0.12),
                                          borderRadius: AppRadii.pillRadius,
                                        ),
                                        child: Text(
                                          'Best $bestScore',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: category.color,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  scenario.title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  scenario.subtitle,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],

              if (catDrills.isNotEmpty) ...[
                const SizedBox(height: 20),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 130),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(
                        title: 'Quick drills',
                        subtitle:
                            '$masteredDrills of ${catDrills.length} mastered in ${category.label}',
                      ),
                      const SizedBox(height: 12),
                      PressableCard(
                        onTap: () => _openDrills(context, catDrills),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: category.color.withValues(
                                  alpha: isDark ? 0.22 : 0.12,
                                ),
                                borderRadius:
                                    BorderRadius.circular(AppRadii.md),
                              ),
                              child: Icon(
                                Icons.bolt_outlined,
                                color: category.color,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Practice ${catDrills.length} ${category.label.toLowerCase()} ${catDrills.length == 1 ? 'drill' : 'drills'}',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  SmoothProgressBar(
                                    value: masteredDrills / catDrills.length,
                                    color: category.color,
                                    height: 6,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Icon(
                              Icons.play_circle_outline_rounded,
                              color: category.color,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              if (catTopics.isNotEmpty) ...[
                const SizedBox(height: 24),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 170),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(
                        title: 'Conversation prompts',
                        subtitle:
                            'Explore daily prompts from ${category.label}',
                      ),
                      const SizedBox(height: 12),
                      ...catTopics.map(
                        (topic) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: PressableCard(
                            onTap: () => _openDailyTopic(context, topic),
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  size: 18,
                                  color: category.color,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        topic.title,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        topic.question,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          color: colors.onSurfaceVariant,
                                          height: 1.38,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: colors.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.2 : 0.1),
        borderRadius: AppRadii.pillRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
