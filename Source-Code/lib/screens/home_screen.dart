import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/daily_topic.dart';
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
import '../widgets/talkora_logo.dart';
import 'ai_partner_screen.dart';
import 'category_detail_screen.dart';
import 'challenges_screen.dart';
import 'daily_topic_screen.dart';
import 'lesson_detail_screen.dart';
import 'notifications_screen.dart';
import 'roleplay_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  final TalkoraController controller;
  final ValueChanged<int> onNavigateTab;

  String _timeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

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

  void _openDailyTopic(
    BuildContext context,
    DailyConversationTopic topic,
    DateTime date,
  ) {
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        DailyTopicScreen(
          controller: controller,
          topic: topic,
          topicDate: date,
          isToday: true,
        ),
      ),
    );
  }

  void _openCategory(BuildContext context, LessonCategory category) {
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        CategoryDetailScreen(
          controller: controller,
          category: category,
        ),
      ),
    );
  }

  void _openSearch(BuildContext context) {
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        SearchScreen(controller: controller),
      ),
    );
  }

  void _openAiPartner(BuildContext context) {
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        AiPartnerScreen(controller: controller),
      ),
    );
  }

  void _openChallenges(BuildContext context) {
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        ChallengesScreen(controller: controller),
      ),
    );
  }

  void _openNotifications(BuildContext context) {
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        NotificationsScreen(
          controller: controller,
          onNavigateTab: onNavigateTab,
        ),
      ),
    );
  }

  Future<void> _showGoalPicker(BuildContext context) async {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final currentGoal = controller.progress.dailyGoal;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Daily learning goal',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Choose how many lessons, roleplays, or drills you want to complete each day.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: AppConstants.dailyGoalOptions.map((goal) {
                  final selected = goal == currentGoal;
                  return ChoiceChip(
                    label: Text('$goal ${goal == 1 ? 'activity' : 'activities'} / day'),
                    selected: selected,
                    onSelected: (_) async {
                      await controller.setDailyGoal(goal);
                      if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final progress = controller.progress;
    final nextLesson = controller.nextRecommendedLesson;
    final recScenarios = controller.recommendedScenarios;
    final recLessons = controller.recommendedLessons;
    final today = DateTime.now();
    final todayTopic = controller.todayDailyTopic;
    final todayCompletion = controller.dailyTopicCompletionForDate(today);
    final dailyTopicDone = todayCompletion != null;
    final todayChallenge = controller.todayChallenge;
    final challengeCount =
        controller.challengeProgressCount(todayChallenge, now: today);
    final challengeDone =
        controller.isChallengeCompleted(todayChallenge, now: today);
    final weeklyDone = controller.completedChallengesThisWeekCount;
    final weeklyTotal = controller.weeklyChallenges.length;
    final unreadReminders = controller.unreadRemindersCount;
    final todayDone = controller.dailyActivitiesToday;
    final goalReached = todayDone >= progress.dailyGoal;
    final overallProgress = controller.overallLearningProgress;
    final overallPct = (overallProgress * 100).round();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
        children: [
          // 1. Welcome Message Header
          FadeSlideIn(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const TalkoraLogo(size: 32, showShadow: false),
                          const SizedBox(width: 10),
                          Text(
                            AppConstants.appName,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                              color: colors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${_timeGreeting()}, ${progress.learnerName}',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${progress.learningLevel.label} · ${Formatters.levelTitle(progress.level)} · Ready to practice?',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => _openNotifications(context),
                      tooltip: 'Notifications and reminders',
                      visualDensity: VisualDensity.compact,
                      icon: Badge(
                        isLabelVisible: unreadReminders > 0,
                        label: Text('$unreadReminders'),
                        child: Icon(
                          unreadReminders > 0
                              ? Icons.notifications_active_outlined
                              : Icons.notifications_none_rounded,
                          size: 22,
                          color: unreadReminders > 0
                              ? colors.primary
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: (isDark
                                ? AppColors.accentGoldLight
                                : AppColors.accentGold)
                            .withValues(alpha: isDark ? 0.16 : 0.12),
                        borderRadius: AppRadii.pillRadius,
                        border: Border.all(
                          color: (isDark
                                  ? AppColors.accentGoldLight
                                  : AppColors.accentGold)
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
                            '${progress.streakDays}d',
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
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Quick Search Bar
          FadeSlideIn(
            delay: const Duration(milliseconds: 25),
            child: PressableCard(
              onTap: () => _openSearch(context),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              borderRadius: BorderRadius.circular(AppRadii.md + 2),
              child: Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Search conversation topics & lessons...',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: colors.primary,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 2. Daily Learning Goal Card
          FadeSlideIn(
            delay: const Duration(milliseconds: 50),
            child: PressableCard(
              onTap: () => _showGoalPicker(context),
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
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                goalReached
                                    ? 'Daily goal reached!'
                                    : 'Daily learning goal',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.tune_rounded,
                              size: 17,
                              color: colors.onSurfaceVariant,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          goalReached
                              ? 'Great consistency! Try a bonus roleplay to keep momentum.'
                              : 'Complete ${progress.dailyGoal - todayDone} more ${progress.dailyGoal - todayDone == 1 ? 'activity' : 'activities'} to hit today\'s target.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.42,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Compact daily step dots
                        Row(
                          children: List.generate(
                            progress.dailyGoal.clamp(1, 5),
                            (i) {
                              final filled = i < todayDone;
                              return Expanded(
                                child: Container(
                                  height: 6,
                                  margin: EdgeInsets.only(
                                    right: i == progress.dailyGoal - 1 ? 0 : 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: filled
                                        ? (goalReached
                                            ? AppColors.success
                                            : colors.primary)
                                        : colors.primary.withValues(alpha: 0.12),
                                    borderRadius: AppRadii.pillRadius,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Tap to adjust · Level ${progress.level} (${progress.xpInCurrentLevel}/${AppConstants.xpPerLevel} XP)',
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

          // 2b. Daily Conversation Topic Section
          FadeSlideIn(
            delay: const Duration(milliseconds: 70),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: 'Daily conversation',
                  subtitle:
                      '${Formatters.shortDate(today)} · One new topic every day',
                  actionLabel: dailyTopicDone ? 'Review' : 'Open',
                  onAction: () => _openDailyTopic(context, todayTopic, today),
                ),
                const SizedBox(height: 12),
                PressableCard(
                  onTap: () => _openDailyTopic(context, todayTopic, today),
                  padding: const EdgeInsets.all(18),
                  borderColor: dailyTopicDone
                      ? AppColors.success.withValues(alpha: 0.32)
                      : colors.primary.withValues(alpha: 0.24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CategoryBadge(
                            category: todayTopic.category,
                            compact: true,
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: (dailyTopicDone
                                      ? AppColors.success
                                      : colors.secondary)
                                  .withValues(alpha: isDark ? 0.22 : 0.12),
                              borderRadius: AppRadii.pillRadius,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  dailyTopicDone
                                      ? Icons.check_circle_rounded
                                      : Icons.auto_awesome_outlined,
                                  size: 12,
                                  color: dailyTopicDone
                                      ? AppColors.success
                                      : colors.secondary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  dailyTopicDone ? 'DONE' : 'NEW TODAY',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5,
                                    color: dailyTopicDone
                                        ? AppColors.success
                                        : colors.secondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '+${todayTopic.xpReward} XP',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: isDark
                                  ? AppColors.accentGoldLight
                                  : AppColors.accentGold,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        todayTopic.title,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '"${todayTopic.question}"',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.32,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Icon(
                            dailyTopicDone
                                ? Icons.task_alt_rounded
                                : Icons.schedule_outlined,
                            size: 14,
                            color: dailyTopicDone
                                ? AppColors.success
                                : colors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              todayCompletion != null
                                  ? (todayCompletion.overallScore != null
                                      ? 'Completed today · Score ${todayCompletion.overallScore}'
                                      : 'Completed today · Next topic in ${Formatters.timeUntilTomorrow()}')
                                  : '${Formatters.minutesLabel(todayTopic.durationMinutes)} · New topic in ${Formatters.timeUntilTomorrow()}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: dailyTopicDone
                                    ? AppColors.success
                                    : colors.onSurfaceVariant,
                                fontWeight: dailyTopicDone
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 17,
                            color: colors.primary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 2c. Speaking Challenges Preview Card
          FadeSlideIn(
            delay: const Duration(milliseconds: 80),
            child: PressableCard(
              onTap: () => _openChallenges(context),
              padding: const EdgeInsets.all(16),
              borderColor: (challengeDone
                      ? AppColors.success
                      : (isDark
                          ? AppColors.accentGoldLight
                          : AppColors.accentGold))
                  .withValues(alpha: isDark ? 0.34 : 0.26),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: (challengeDone
                              ? AppColors.success
                              : (isDark
                                  ? AppColors.accentGoldLight
                                  : AppColors.accentGold))
                          .withValues(alpha: isDark ? 0.2 : 0.12),
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: Icon(
                      challengeDone
                          ? Icons.emoji_events_rounded
                          : Icons.flag_outlined,
                      size: 22,
                      color: challengeDone
                          ? AppColors.success
                          : (isDark
                              ? AppColors.accentGoldLight
                              : AppColors.accentGold),
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              challengeDone
                                  ? 'DAILY CHALLENGE · DONE'
                                  : 'SPEAKING CHALLENGES',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: challengeDone
                                    ? AppColors.success
                                    : (isDark
                                        ? AppColors.accentGoldLight
                                        : AppColors.accentGold),
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                                fontSize: 10,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              'Weekly $weeklyDone/$weeklyTotal',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          todayChallenge.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: SmoothProgressBar(
                                value: todayChallenge.targetCount <= 0
                                    ? 0
                                    : challengeCount /
                                        todayChallenge.targetCount,
                                color: challengeDone
                                    ? AppColors.success
                                    : (isDark
                                        ? AppColors.accentGoldLight
                                        : AppColors.accentGold),
                                height: 5,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '$challengeCount/${todayChallenge.targetCount}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: colors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Hero Continue Lesson Card
          if (nextLesson != null)
            FadeSlideIn(
              delay: const Duration(milliseconds: 90),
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
                  boxShadow:
                      AppShadows.hero(AppColors.primary, theme.brightness),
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
                                : 'UP NEXT FOR YOU',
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
                              Formatters.minutesLabel(
                                nextLesson.durationMinutes,
                              ),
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
                    const SizedBox(height: 15),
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
                    const SizedBox(height: 18),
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
                          icon: const Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 17,
                          ),
                          label: const Text('Practice'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _openAiPartner(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.36),
                            ),
                          ),
                          icon: const Icon(
                            Icons.auto_awesome_outlined,
                            size: 17,
                          ),
                          label: const Text('AI partner'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),

          // 3. Learning Progress Section
          FadeSlideIn(
            delay: const Duration(milliseconds: 130),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: 'Learning progress',
                  subtitle: '$overallPct% of your communication journey complete',
                  actionLabel: 'Details',
                  onAction: () => onNavigateTab(3),
                ),
                const SizedBox(height: 12),
                PressableCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Overall completion',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '$overallPct%',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SmoothProgressBar(
                        value: overallProgress,
                        color: colors.primary,
                        height: 8,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _InlineProgressPill(
                              icon: Icons.menu_book_outlined,
                              label: 'Lessons',
                              value:
                                  '${controller.completedLessonsCount}/${controller.lessons.length}',
                              color: isDark
                                  ? AppColors.primaryLight
                                  : AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _InlineProgressPill(
                              icon: Icons.forum_outlined,
                              label: 'Roleplays',
                              value: '${controller.practiceSessionsCount}',
                              color: isDark
                                  ? AppColors.secondaryLight
                                  : AppColors.secondary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _InlineProgressPill(
                              icon: Icons.bolt_outlined,
                              label: 'Drills',
                              value:
                                  '${controller.completedDrillsCount}/${controller.drills.length}',
                              color: isDark
                                  ? AppColors.accentGoldLight
                                  : AppColors.accentGold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: MetricTile(
                        icon: Icons.bolt_outlined,
                        label: 'Total XP',
                        value: '${progress.xp}',
                        accent: isDark
                            ? AppColors.accentGoldLight
                            : AppColors.accentGold,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: MetricTile(
                        icon: Icons.insights_outlined,
                        label: 'Avg score',
                        value: progress.sessionHistory.isEmpty
                            ? '—'
                            : '${progress.averageSessionScore.round()}',
                        accent: colors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: MetricTile(
                        icon: Icons.bookmark_border_rounded,
                        label: 'Saved',
                        value: '${progress.savedPhrases.length}',
                        accent: isDark
                            ? AppColors.secondaryLight
                            : AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),

          // 4. Recommended Conversation Topics
          FadeSlideIn(
            delay: const Duration(milliseconds: 170),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: 'Recommended conversation topics',
                  subtitle: progress.interests.isNotEmpty
                      ? 'Tailored to your level and interests'
                      : 'Popular scenarios to build natural fluency',
                  actionLabel: 'Practice all',
                  onAction: () => onNavigateTab(2),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 192,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: recScenarios.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final scenario = recScenarios[index];
                      return SizedBox(
                        width: 264,
                        child: PressableCard(
                          onTap: () => _openScenario(context, scenario),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CategoryBadge(
                                    category: scenario.category,
                                    compact: true,
                                  ),
                                  const Spacer(),
                                  Icon(
                                    Icons.schedule_outlined,
                                    size: 13.5,
                                    color: colors.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    Formatters.minutesLabel(
                                      scenario.durationMinutes,
                                    ),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                scenario.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                scenario.subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  height: 1.4,
                                ),
                              ),
                              const Spacer(),
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 12,
                                    backgroundColor: scenario.category.color
                                        .withValues(alpha: isDark ? 0.22 : 0.12),
                                    child: Text(
                                      scenario.partnerName[0],
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: scenario.category.color,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Roleplay · ${scenario.partnerName}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 16,
                                    color: colors.primary,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                // Recommended guided lessons compact list
                ...recLessons.take(2).map(
                      (lesson) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: PressableCard(
                          onTap: () => _openLesson(context, lesson),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: lesson.category.color
                                      .withValues(alpha: isDark ? 0.2 : 0.11),
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.sm + 2),
                                ),
                                child: Icon(
                                  lesson.category.icon,
                                  size: 19,
                                  color: lesson.category.color,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      lesson.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Guided lesson · ${lesson.category.label} · ${Formatters.minutesLabel(lesson.durationMinutes)}',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: colors.onSurfaceVariant,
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
          const SizedBox(height: 22),

          // Conversation Categories Grid
          FadeSlideIn(
            delay: const Duration(milliseconds: 210),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: 'Conversation categories',
                  subtitle: 'Explore lessons, roleplays, and drills by situation',
                  actionLabel: 'Browse',
                  onAction: () => onNavigateTab(1),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    const spacing = 12.0;
                    final cardWidth = (constraints.maxWidth - spacing) / 2;
                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: LessonCategory.values.map((category) {
                        final mastery = controller.categoryMastery(category);
                        final masteryPct = (mastery * 100).round();
                        final lessonCount =
                            controller.lessonsInCategory(category).length;
                        final roleplayCount =
                            controller.scenariosInCategory(category).length;
                        return SizedBox(
                          width: cardWidth,
                          child: PressableCard(
                            onTap: () => _openCategory(context, category),
                            padding: const EdgeInsets.all(14),
                            borderColor: category.color.withValues(
                              alpha: isDark ? 0.3 : 0.2,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: category.color.withValues(
                                          alpha: isDark ? 0.22 : 0.12,
                                        ),
                                        borderRadius:
                                            BorderRadius.circular(AppRadii.sm + 2),
                                      ),
                                      child: Icon(
                                        category.icon,
                                        size: 19,
                                        color: category.color,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      '$masteryPct%',
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: category.color,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  category.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$lessonCount ${lessonCount == 1 ? 'lesson' : 'lessons'} · $roleplayCount ${roleplayCount == 1 ? 'roleplay' : 'roleplays'}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                SmoothProgressBar(
                                  value: mastery,
                                  color: category.color,
                                  height: 5,
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineProgressPill extends StatelessWidget {
  const _InlineProgressPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 10.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
