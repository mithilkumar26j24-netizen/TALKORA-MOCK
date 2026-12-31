import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/lesson.dart';
import '../models/scenario.dart';
import '../providers/talkora_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/category_badge.dart';
import '../widgets/metric_tile.dart';
import '../widgets/progress_ring.dart';
import '../widgets/section_header.dart';
import 'lesson_detail_screen.dart';
import 'roleplay_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  final TalkoraController controller;
  final ValueChanged<int> onNavigateTab;

  void _openLesson(BuildContext context, Lesson lesson) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LessonDetailScreen(
          controller: controller,
          lesson: lesson,
        ),
      ),
    );
  }

  void _openScenario(BuildContext context, RoleplayScenario scenario) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RoleplayScreen(
          controller: controller,
          scenario: scenario,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final progress = controller.progress;
    final nextLesson = controller.nextRecommendedLesson;
    final featuredScenario = controller.scenarios.first;
    final todayDone = controller.dailyActivitiesToday;
    final goalReached = todayDone >= progress.dailyGoal;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.forum_rounded,
                            color: Colors.white,
                            size: 17,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          AppConstants.appName,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Hello, ${progress.learnerName} · ${Formatters.levelTitle(progress.level)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: AppColors.accentGold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      size: 18,
                      color: AppColors.accentGold,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${progress.streakDays}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.accentGold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Daily goal card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  ProgressRing(
                    progress: controller.dailyGoalRatio,
                    label: '$todayDone/${progress.dailyGoal}',
                    sublabel: 'today',
                    color: goalReached ? AppColors.success : AppColors.primary,
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          goalReached ? 'Daily goal reached!' : 'Daily practice goal',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          goalReached
                              ? 'Great consistency! Try a bonus roleplay or drill to sharpen your fluency.'
                              : 'Complete ${progress.dailyGoal - todayDone} more guided lesson, roleplay, or drill today.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(
                          value: progress.xpInCurrentLevel / AppConstants.xpPerLevel,
                          borderRadius: BorderRadius.circular(999),
                          minHeight: 6,
                          backgroundColor: colors.primary.withValues(alpha: 0.12),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Level ${progress.level} · ${progress.xpInCurrentLevel}/${AppConstants.xpPerLevel} XP to next level',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Hero Continue Lesson Card
          if (nextLesson != null)
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primary, AppColors.primaryDark],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          controller.isLessonCompleted(nextLesson.id)
                              ? 'RECOMMENDED REVIEW'
                              : 'NEXT GUIDED LESSON',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        Formatters.minutesLabel(nextLesson.durationMinutes),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    nextLesson.title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      height: 1.18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    nextLesson.subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: () => _openLesson(context, nextLesson),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primaryDark,
                        ),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Start lesson'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => onNavigateTab(2),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.45),
                          ),
                        ),
                        icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                        label: const Text('Practice live'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          const SizedBox(height: 22),
          // Snapshot Metrics
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  icon: Icons.menu_book_rounded,
                  label: 'Lessons done',
                  value: '${controller.completedLessonsCount}/${controller.lessons.length}',
                  accent: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricTile(
                  icon: Icons.record_voice_over_rounded,
                  label: 'Roleplays',
                  value: '${controller.practiceSessionsCount}',
                  accent: AppColors.secondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricTile(
                  icon: Icons.bolt_rounded,
                  label: 'Total XP',
                  value: '${progress.xp}',
                  accent: AppColors.accentGold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Spotlight Roleplay
          SectionHeader(
            title: 'Try an interactive roleplay',
            subtitle: 'Practice real moments with instant coaching',
            actionLabel: 'See all',
            onAction: () => onNavigateTab(2),
          ),
          const SizedBox(height: 12),
          Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _openScenario(context, featuredScenario),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CategoryBadge(category: featuredScenario.category, compact: true),
                        const Spacer(),
                        Icon(
                          Icons.schedule_rounded,
                          size: 14,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          Formatters.minutesLabel(featuredScenario.durationMinutes),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      featuredScenario.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      featuredScenario.subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor:
                              featuredScenario.category.color.withValues(alpha: 0.16),
                          child: Text(
                            featuredScenario.partnerName[0],
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: featuredScenario.category.color,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'With ${featuredScenario.partnerName} · ${featuredScenario.partnerRole}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Icon(Icons.arrow_forward_rounded, size: 18),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Explore skills
          SectionHeader(
            title: 'Focus areas',
            subtitle: 'Tap a skill to jump into guided lessons',
            actionLabel: 'Browse',
            onAction: () => onNavigateTab(1),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: LessonCategory.values.map((category) {
              final masteryPct = (controller.categoryMastery(category) * 100).round();
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => onNavigateTab(1),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: category.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: category.color.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(category.icon, size: 18, color: category.color),
                      const SizedBox(width: 8),
                      Text(
                        category.label,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$masteryPct%',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: category.color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
