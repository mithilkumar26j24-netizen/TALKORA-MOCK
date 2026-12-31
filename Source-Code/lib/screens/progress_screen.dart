import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/achievement.dart';
import '../models/lesson.dart';
import '../providers/talkora_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/metric_tile.dart';
import '../widgets/motion.dart';
import '../widgets/section_header.dart';
import 'achievements_screen.dart';
import 'learning_history_screen.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.controller});

  final TalkoraController controller;

  Future<void> _copyPhrase(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied phrase to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _showAddPhraseDialog(BuildContext context) async {
    final phraseCtrl = TextEditingController();
    final contextCtrl = TextEditingController();
    LessonCategory selectedCategory = LessonCategory.dailyLife;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return AlertDialog(
              title: const Text('Add custom phrase'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: phraseCtrl,
                      maxLines: 2,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Phrase',
                        hintText: 'e.g. Thanks for walking me through that.',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: contextCtrl,
                      decoration: const InputDecoration(
                        labelText: 'When to use it',
                        hintText: 'e.g. After a meeting update',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<LessonCategory>(
                      initialValue: selectedCategory,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: LessonCategory.values
                          .map(
                            (cat) => DropdownMenuItem(
                              value: cat,
                              child: Text(cat.label),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => selectedCategory = value);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    if (phraseCtrl.text.trim().isEmpty) return;
                    await controller.addCustomPhrase(
                      phrase: phraseCtrl.text,
                      context: contextCtrl.text,
                      category: selectedCategory.label,
                    );
                    if (dialogContext.mounted) {
                      Navigator.of(dialogContext).pop();
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
    phraseCtrl.dispose();
    contextCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final progress = controller.progress;
    final avgScore = progress.averageSessionScore.round();
    final overall = controller.overallLearningProgress;
    final overallPct = (overall * 100).round();
    final achievements = controller.learningAchievements;
    final unlockedCount = controller.unlockedAchievementsCount;
    final lessonsDone = controller.completedLessonsCount;
    final lessonsTotal = controller.lessons.length;
    final drillsDone = controller.completedDrillsCount;
    final drillsTotal = controller.drills.length;
    final guidedDone = controller.completedGuidedCount;
    final guidedTotal = controller.guidedConversations.length;
    final qaDone = controller.completedQaCount;
    final qaTotal = controller.qaQuestions.length;
    final dailyTopicsDone = controller.completedDailyTopicsCount;
    final challengesDone = controller.completedChallengesTotalCount;
    final activitiesDone = controller.completedActivitiesCount;
    final sessionsDone = controller.practiceSessionsCount;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
        children: [
          FadeSlideIn(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Progress Dashboard',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Your completed lessons, activities, sessions, and learning milestones.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          FadeSlideIn(
            delay: const Duration(milliseconds: 35),
            child: Row(
              children: [
                Expanded(
                  child: MetricTile(
                    icon: Icons.local_fire_department_outlined,
                    label: 'Streak',
                    value: '${progress.streakDays}d',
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
                    value: progress.sessionHistory.isEmpty ? '—' : '$avgScore',
                    accent: colors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MetricTile(
                    icon: Icons.bookmark_border_rounded,
                    label: 'Phrases',
                    value: '${progress.savedPhrases.length}',
                    accent: isDark
                        ? AppColors.secondaryLight
                        : AppColors.secondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          FadeSlideIn(
            delay: const Duration(milliseconds: 65),
            child: PressableCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Overall journey',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '$overallPct%',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SmoothProgressBar(
                    value: overall,
                    color: colors.primary,
                    height: 8,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Level ${progress.level} (${Formatters.levelTitle(progress.level)}) · ${progress.xp} XP earned',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 2x2 Summary Dashboard Cards
          FadeSlideIn(
            delay: const Duration(milliseconds: 90),
            child: LayoutBuilder(
              builder: (context, constraints) {
                const spacing = 12.0;
                final tileWidth = (constraints.maxWidth - spacing) / 2;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    SizedBox(
                      width: tileWidth,
                      child: _DashboardCountCard(
                        icon: Icons.menu_book_outlined,
                        label: 'Completed lessons',
                        value: '$lessonsDone/$lessonsTotal',
                        subtitle: lessonsTotal == 0
                            ? '0%'
                            : '${((lessonsDone / lessonsTotal) * 100).round()}% done',
                        color: isDark
                            ? AppColors.primaryLight
                            : AppColors.primary,
                      ),
                    ),
                    SizedBox(
                      width: tileWidth,
                      child: _DashboardCountCard(
                        icon: Icons.task_alt_rounded,
                        label: 'Completed activities',
                        value: '$activitiesDone',
                        subtitle: 'Drills, Q&As, topics & challenges',
                        color: AppColors.accentBlue,
                      ),
                    ),
                    SizedBox(
                      width: tileWidth,
                      child: _DashboardCountCard(
                        icon: Icons.forum_outlined,
                        label: 'Practice sessions',
                        value: '$sessionsDone',
                        subtitle: progress.sessionHistory.isEmpty
                            ? 'Roleplays & AI partner'
                            : 'Avg score $avgScore',
                        color: isDark
                            ? AppColors.secondaryLight
                            : AppColors.secondary,
                      ),
                    ),
                    SizedBox(
                      width: tileWidth,
                      child: _DashboardCountCard(
                        icon: Icons.emoji_events_outlined,
                        label: 'Achievements',
                        value: '$unlockedCount/${achievements.length}',
                        subtitle: unlockedCount == achievements.length
                            ? 'All unlocked!'
                            : '${achievements.length - unlockedCount} to unlock',
                        color: isDark
                            ? AppColors.accentGoldLight
                            : AppColors.accentGold,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          // Learning History & Notes Card
          FadeSlideIn(
            delay: const Duration(milliseconds: 100),
            child: PressableCard(
              onTap: () => Navigator.of(context).push(
                buildSmoothRoute<void>(
                  LearningHistoryScreen(controller: controller),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(
                        alpha: isDark ? 0.22 : 0.11,
                      ),
                      borderRadius: BorderRadius.circular(AppRadii.sm + 2),
                    ),
                    child: Icon(
                      Icons.history_edu_outlined,
                      size: 20,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Learning history & notes',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          '${controller.learningHistory.length} logged · ${controller.sortedConversationNotes.length} saved notes',
                          style: theme.textTheme.labelSmall?.copyWith(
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
          const SizedBox(height: 24),

          // Activity Breakdown
          FadeSlideIn(
            delay: const Duration(milliseconds: 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Activity breakdown',
                  subtitle: 'Progress across every way you practice in Talkora',
                ),
                const SizedBox(height: 12),
                PressableCard(
                  child: Column(
                    children: [
                      _BreakdownRow(
                        icon: Icons.menu_book_outlined,
                        label: 'Guided lessons',
                        value: '$lessonsDone/$lessonsTotal',
                        ratio: lessonsTotal == 0 ? 0 : lessonsDone / lessonsTotal,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: 13),
                      _BreakdownRow(
                        icon: Icons.bolt_outlined,
                        label: 'Quick drills',
                        value: '$drillsDone/$drillsTotal',
                        ratio: drillsTotal == 0 ? 0 : drillsDone / drillsTotal,
                        color: AppColors.secondary,
                      ),
                      const SizedBox(height: 13),
                      _BreakdownRow(
                        icon: Icons.question_answer_outlined,
                        label: 'Guided Q&A practices',
                        value: '$guidedDone/$guidedTotal',
                        ratio: guidedTotal == 0 ? 0 : guidedDone / guidedTotal,
                        color: AppColors.accentSage,
                      ),
                      const SizedBox(height: 13),
                      _BreakdownRow(
                        icon: Icons.quiz_outlined,
                        label: 'Q&A feedback activities',
                        value: '$qaDone/$qaTotal',
                        ratio: qaTotal == 0 ? 0 : qaDone / qaTotal,
                        color: AppColors.accentPlum,
                      ),
                      const SizedBox(height: 13),
                      _BreakdownRow(
                        icon: Icons.today_outlined,
                        label: 'Daily conversations',
                        value: '$dailyTopicsDone completed',
                        ratio: (dailyTopicsDone / 7).clamp(0.0, 1.0),
                        color: AppColors.accentBlue,
                      ),
                      const SizedBox(height: 13),
                      _BreakdownRow(
                        icon: Icons.flag_outlined,
                        label: 'Speaking challenges',
                        value: '$challengesDone completed',
                        ratio: (challengesDone / 5).clamp(0.0, 1.0),
                        color: AppColors.accentGold,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Learning Achievements
          FadeSlideIn(
            delay: const Duration(milliseconds: 130),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: 'Learning achievements',
                  subtitle: '$unlockedCount of ${achievements.length} badges unlocked',
                  actionLabel: 'View all',
                  onAction: () => Navigator.of(context).push(
                    buildSmoothRoute<void>(
                      AchievementsScreen(controller: controller),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    const spacing = 10.0;
                    final cardWidth = (constraints.maxWidth - spacing) / 2;
                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: achievements.take(6).map((achievement) {
                        return SizedBox(
                          width: cardWidth,
                          child: _AchievementCard(achievement: achievement),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Skill Mastery
          FadeSlideIn(
            delay: const Duration(milliseconds: 150),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Skill mastery',
                  subtitle: 'Grows as you complete lessons, drills, and roleplays',
                ),
                const SizedBox(height: 12),
                PressableCard(
                  child: Column(
                    children: LessonCategory.values.map((category) {
                      final ratio = controller.categoryMastery(category);
                      final pct = (ratio * 100).round();
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: category == LessonCategory.values.last ? 0 : 15,
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(
                                  category.icon,
                                  size: 17,
                                  color: category.color,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    category.label,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  '$pct%',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: category.color,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 7),
                            SmoothProgressBar(
                              value: ratio,
                              color: category.color,
                              height: 6.5,
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Saved Phrasebook
          FadeSlideIn(
            delay: const Duration(milliseconds: 170),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: 'Saved phrasebook',
                  subtitle: 'Your go-to lines for real conversations',
                  actionLabel: 'Add',
                  onAction: () => _showAddPhraseDialog(context),
                ),
                const SizedBox(height: 12),
                if (progress.savedPhrases.isEmpty)
                  EmptyState(
                    icon: Icons.bookmark_add_outlined,
                    title: 'No phrases saved yet',
                    message:
                        'Bookmark lines during any lesson or save your own go-to openers here.',
                    actionLabel: 'Add your first phrase',
                    onAction: () => _showAddPhraseDialog(context),
                  )
                else
                  PressableCard(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      children:
                          List.generate(progress.savedPhrases.length, (i) {
                        final item = progress.savedPhrases[i];
                        return Column(
                          children: [
                            ListTile(
                              title: Text(
                                '"${item.phrase}"',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '${item.category} · ${item.context}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    onPressed: () =>
                                        _copyPhrase(context, item.phrase),
                                    icon: const Icon(
                                      Icons.copy_outlined,
                                      size: 18,
                                    ),
                                    tooltip: 'Copy',
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  IconButton(
                                    onPressed: () =>
                                        controller.removePhrase(item.id),
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 19,
                                    ),
                                    tooltip: 'Remove',
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ),
                            ),
                            if (i != progress.savedPhrases.length - 1)
                              const Divider(indent: 16, endIndent: 16),
                          ],
                        );
                      }),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Recent Practice Sessions
          FadeSlideIn(
            delay: const Duration(milliseconds: 195),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Recent practice sessions',
                  subtitle: 'Scores from roleplays and AI partner chats',
                ),
                const SizedBox(height: 12),
                if (progress.sessionHistory.isEmpty)
                  const EmptyState(
                    icon: Icons.history_rounded,
                    title: 'No sessions yet',
                    message:
                        'Complete a roleplay or AI partner chat in Practice to track clarity, empathy, and confidence.',
                  )
                else
                  PressableCard(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      children: List.generate(
                        progress.sessionHistory.take(8).length,
                        (i) {
                          final session = progress.sessionHistory[i];
                          return Column(
                            children: [
                              ListTile(
                                leading: CircleAvatar(
                                  backgroundColor:
                                      colors.primary.withValues(alpha: 0.12),
                                  child: Text(
                                    '${session.overallScore}',
                                    style: TextStyle(
                                      color: colors.primary,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  session.scenarioTitle,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Text(
                                  '${Formatters.relativeDate(session.completedAt)} · C ${session.clarityScore} · E ${session.empathyScore} · Co ${session.confidenceScore}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                trailing: session.usedCustomReplies
                                    ? Tooltip(
                                        message: 'Used your own phrasing',
                                        child: Icon(
                                          Icons.edit_note_rounded,
                                          color: colors.primary,
                                          size: 20,
                                        ),
                                      )
                                    : null,
                              ),
                              if (i !=
                                  progress.sessionHistory.take(8).length - 1)
                                const Divider(indent: 16, endIndent: 16),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardCountCard extends StatelessWidget {
  const _DashboardCountCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return PressableCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.22 : 0.12),
              borderRadius: BorderRadius.circular(AppRadii.sm + 2),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontSize: 10.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.ratio,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, size: 17, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              value,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SmoothProgressBar(
          value: ratio,
          color: color,
          height: 5.5,
        ),
      ],
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({required this.achievement});

  final LearningAchievement achievement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final unlocked = achievement.isUnlocked;
    final accent = unlocked ? achievement.color : colors.onSurfaceVariant;
    final clampedCurrent = achievement.current.clamp(0, achievement.target);

    return PressableCard(
      padding: const EdgeInsets.all(13),
      color: unlocked
          ? achievement.color.withValues(alpha: isDark ? 0.14 : 0.06)
          : colors.surface,
      borderColor: unlocked
          ? achievement.color.withValues(alpha: isDark ? 0.36 : 0.28)
          : colors.outlineVariant,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isDark ? 0.22 : 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  unlocked ? Icons.check_rounded : achievement.icon,
                  size: 17,
                  color: accent,
                ),
              ),
              const Spacer(),
              Text(
                unlocked ? 'Unlocked' : '$clampedCurrent/${achievement.target}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: unlocked ? achievement.color : colors.onSurfaceVariant,
                  fontWeight: FontWeight.w800,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            achievement.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            achievement.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.28,
            ),
          ),
          const SizedBox(height: 8),
          SmoothProgressBar(
            value: achievement.progressRatio,
            color: unlocked ? achievement.color : colors.outline,
            height: 4.5,
          ),
        ],
      ),
    );
  }
}
