import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/lesson.dart';
import '../models/scenario.dart';
import '../providers/talkora_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/category_badge.dart';
import '../widgets/metric_tile.dart';
import '../widgets/motion.dart';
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final progress = controller.progress;
    final nextLesson = controller.nextRecommendedLesson;
    final featuredScenario = controller.scenarios.first;
    final todayDone = controller.dailyActivitiesToday;
    final goalReached = todayDone >= progress.dailyGoal;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
        children: [
          // Header
          FadeSlideIn(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [AppColors.primary, AppColors.primaryDeep],
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.forum_outlined,
                              color: Colors.white,
                              size: 17,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            AppConstants.appName,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Hello, ${progress.learnerName} · ${Formatters.levelTitle(progress.level)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: (isDark ? AppColors.accentGoldLight : AppColors.accentGold)
                        .withValues(alpha: isDark ? 0.16 : 0.12),
                    borderRadius: AppRadii.pillRadius,
                    border: Border.all(
                      color: (isDark ? AppColors.accentGoldLight : AppColors.accentGold)
                          .withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.local_fire_department_outlined,
                        size: 17,
                        color: isDark
                            ? AppColors.accentGoldLight
                            : AppColors.accentGold,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${progress.streakDays}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? AppColors.accentGoldLight
                              : AppColors.accentGold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Daily Goal Card
          FadeSlideIn(
            delay: const Duration(milliseconds: 50),
            child: PressableCard(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  ProgressRing(
                    progress: controller.dailyGoalRatio,
                    label: '$todayDone/${progress.dailyGoal}',
                    sublabel: 'today',
                    color: goalReached ? AppColors.success : colors.primary,
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          goalReached
                              ? 'Daily goal reached'
                              : 'Daily practice goal',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          goalReached
                              ? 'Consistent practice builds calm, natural confidence.'
                              : 'Complete ${progress.dailyGoal - todayDone} more lesson, roleplay, or drill today.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.42,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SmoothProgressBar(
                          value: progress.xpInCurrentLevel / AppConstants.xpPerLevel,
                          height: 6,
                          color: colors.primary,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Level ${progress.level} · ${progress.xpInCurrentLevel}/${AppConstants.xpPerLevel} XP',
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
            FadeSlideIn(
              delay: const Duration(milliseconds: 100),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? const [Color(0xFF145959), Color(0xFF0C3638)]
                        : const [AppColors.primary, AppColors.primaryDeep],
                  ),
                  borderRadius: BorderRadius.circular(AppRadii.xxl - 4),
                  boxShadow: AppShadows.hero(AppColors.primary, theme.brightness),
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
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: AppRadii.pillRadius,
                          ),
                          child: Text(
                            controller.isLessonCompleted(nextLesson.id)
                                ? 'RECOMMENDED REVIEW'
                                : 'NEXT GUIDED LESSON',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.schedule_outlined,
                              size: 13.5,
                              color: Colors.white70,
                            ),
                            const SizedBox(width: 4),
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
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      nextLesson.title,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      nextLesson.subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.84),
                        height: 1.44,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        FilledButton.icon(
                          onPressed: () => _openLesson(context, nextLesson),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.primaryDeep,
                          ),
                          icon: const Icon(Icons.play_arrow_rounded, size: 20),
                          label: const Text('Start lesson'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => onNavigateTab(2),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.36),
                            ),
                          ),
                          icon: const Icon(Icons.chat_bubble_outline_rounded, size: 17),
                          label: const Text('Practice'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 20),

          // Snapshot Metrics
          FadeSlideIn(
            delay: const Duration(milliseconds: 140),
            child: Row(
              children: [
                Expanded(
                  child: MetricTile(
                    icon: Icons.menu_book_outlined,
                    label: 'Lessons',
                    value: '${controller.completedLessonsCount}/${controller.lessons.length}',
                    accent: isDark ? AppColors.primaryLight : AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MetricTile(
                    icon: Icons.forum_outlined,
                    label: 'Roleplays',
                    value: '${controller.practiceSessionsCount}',
                    accent: isDark ? AppColors.secondaryLight : AppColors.secondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MetricTile(
                    icon: Icons.bolt_outlined,
                    label: 'Total XP',
                    value: '${progress.xp}',
                    accent: isDark ? AppColors.accentGoldLight : AppColors.accentGold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),

          // Spotlight Roleplay
          FadeSlideIn(
            delay: const Duration(milliseconds: 180),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: 'Featured roleplay',
                  subtitle: 'Rehearse a real conversation with calm feedback',
                  actionLabel: 'See all',
                  onAction: () => onNavigateTab(2),
                ),
                const SizedBox(height: 12),
                PressableCard(
                  onTap: () => _openScenario(context, featuredScenario),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CategoryBadge(
                            category: featuredScenario.category,
                            compact: true,
                          ),
                          const Spacer(),
                          Icon(
                            Icons.schedule_outlined,
                            size: 14,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            Formatters.minutesLabel(
                              featuredScenario.durationMinutes,
                            ),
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
                          height: 1.42,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: featuredScenario.category.color
                                .withValues(alpha: isDark ? 0.22 : 0.12),
                            child: Text(
                              featuredScenario.partnerName[0],
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: featuredScenario.category.color,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              'With ${featuredScenario.partnerName} · ${featuredScenario.partnerRole}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: colors.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),

          // Focus Areas
          FadeSlideIn(
            delay: const Duration(milliseconds: 220),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: 'Focus areas',
                  subtitle: 'Explore guided skills at your own pace',
                  actionLabel: 'Browse',
                  onAction: () => onNavigateTab(1),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: LessonCategory.values.map((category) {
                    final masteryPct =
                        (controller.categoryMastery(category) * 100).round();
                    return PressableCard(
                      onTap: () => onNavigateTab(1),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 10,
                      ),
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      borderColor: category.color.withValues(alpha: 0.2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(category.icon, size: 16.5, color: category.color),
                          const SizedBox(width: 7),
                          Text(
                            category.label,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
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
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
