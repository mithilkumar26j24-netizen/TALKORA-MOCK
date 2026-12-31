import 'package:material_ui/material_ui.dart';

import '../data/challenges_data.dart';
import '../models/challenge.dart';
import '../providers/talkora_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/category_badge.dart';
import '../widgets/motion.dart';
import '../widgets/section_header.dart';

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({
    super.key,
    required this.controller,
  });

  final TalkoraController controller;

  Future<void> _logStep(
    BuildContext context,
    SpeakingChallenge challenge,
  ) async {
    final completedNow = await controller.logChallengeStep(challenge);
    if (!context.mounted) return;
    final count = controller.challengeProgressCount(challenge);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          completedNow
              ? 'Challenge complete! +${challenge.xpReward} XP'
              : 'Progress logged ($count/${challenge.targetCount}) · +10 XP',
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
        final today = DateTime.now();
        final daily = controller.todayChallenge;
        final dailyCount = controller.challengeProgressCount(daily, now: today);
        final dailyDone = controller.isChallengeCompleted(daily, now: today);
        final weekly = controller.weeklyChallenges;
        final weeklyDoneCount = controller.completedChallengesThisWeekCount;
        final streak = controller.progress.streakDays;

        final upcoming = List.generate(3, (i) {
          final date = DateTime(today.year, today.month, today.day + i + 1);
          return (date: date, challenge: getDailyChallengeForDate(date));
        });

        return Scaffold(
          appBar: AppBar(
            title: const Text('Speaking Challenges'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 36),
            children: [
              // Summary Banner
              FadeSlideIn(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? const [Color(0xFF8C5B16), Color(0xFF56370C)]
                          : const [AppColors.accentGold, Color(0xFF946418)],
                    ),
                    borderRadius: BorderRadius.circular(AppRadii.xxl - 4),
                    boxShadow: AppShadows.hero(
                      AppColors.accentGold,
                      theme.brightness,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CONSISTENCY REWARDS',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        dailyDone && weeklyDoneCount == weekly.length
                            ? 'All challenges complete!'
                            : 'Build your speaking habit',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _HeroStat(
                            label: 'Streak',
                            value: '${streak}d',
                          ),
                          const SizedBox(width: 24),
                          _HeroStat(
                            label: 'Daily',
                            value: dailyDone ? 'Done' : '$dailyCount/${daily.targetCount}',
                          ),
                          const SizedBox(width: 24),
                          _HeroStat(
                            label: 'Weekly',
                            value: '$weeklyDoneCount/${weekly.length}',
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Daily resets in ${Formatters.timeUntilTomorrow()} · Week resets in ${Formatters.timeUntilNextWeek()}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Daily Challenge Section
              FadeSlideIn(
                delay: const Duration(milliseconds: 45),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: 'Daily challenge',
                      subtitle:
                          '${Formatters.shortDate(today)} · New challenge every day',
                    ),
                    const SizedBox(height: 12),
                    _ChallengeCard(
                      challenge: daily,
                      currentCount: dailyCount,
                      isCompleted: dailyDone,
                      accentColor: isDark
                          ? AppColors.accentGoldLight
                          : AppColors.accentGold,
                      onLogStep: () => _logStep(context, daily),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),

              // Weekly Challenges Section
              FadeSlideIn(
                delay: const Duration(milliseconds: 90),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: 'Weekly challenges',
                      subtitle:
                          '$weeklyDoneCount of ${weekly.length} completed · Resets Monday',
                    ),
                    const SizedBox(height: 12),
                    ...weekly.map((challenge) {
                      final count = controller.challengeProgressCount(
                        challenge,
                        now: today,
                      );
                      final done = controller.isChallengeCompleted(
                        challenge,
                        now: today,
                      );
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ChallengeCard(
                          challenge: challenge,
                          currentCount: count,
                          isCompleted: done,
                          accentColor: challenge.category.color,
                          onLogStep: () => _logStep(context, challenge),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Upcoming Daily Preview
              FadeSlideIn(
                delay: const Duration(milliseconds: 130),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(
                      title: 'Coming up next',
                      subtitle: 'Preview the next 3 daily speaking challenges',
                    ),
                    const SizedBox(height: 12),
                    ...upcoming.map((item) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: PressableCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: item.challenge.category.color
                                      .withValues(alpha: isDark ? 0.2 : 0.11),
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.sm + 2),
                                ),
                                child: Icon(
                                  item.challenge.category.icon,
                                  size: 18,
                                  color: item.challenge.category.color,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      Formatters.weekdayMonthDay(item.date),
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                    Text(
                                      item.challenge.title,
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '+${item.challenge.xpReward} XP',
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
          ),
        );
      },
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({
    required this.challenge,
    required this.currentCount,
    required this.isCompleted,
    required this.accentColor,
    required this.onLogStep,
  });

  final SpeakingChallenge challenge;
  final int currentCount;
  final bool isCompleted;
  final Color accentColor;
  final VoidCallback onLogStep;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final ratio = challenge.targetCount <= 0
        ? 0.0
        : (currentCount / challenge.targetCount).clamp(0.0, 1.0);
    final activeColor = isCompleted ? AppColors.success : accentColor;

    return PressableCard(
      borderColor: activeColor.withValues(alpha: isDark ? 0.36 : 0.25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CategoryBadge(category: challenge.category, compact: true),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: activeColor.withValues(alpha: isDark ? 0.22 : 0.12),
                  borderRadius: AppRadii.pillRadius,
                ),
                child: Text(
                  isCompleted
                      ? 'COMPLETED'
                      : challenge.cadence.label.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: activeColor,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '+${challenge.xpReward} XP',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isDark
                      ? AppColors.accentGoldLight
                      : AppColors.accentGold,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Text(
            challenge.title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            challenge.prompt,
            style: theme.textTheme.bodyMedium?.copyWith(
              height: 1.44,
            ),
          ),
          const SizedBox(height: 10),
          ...challenge.tips.map(
            (tip) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.tips_and_updates_outlined,
                    size: 14,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      tip,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.36,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SmoothProgressBar(
                  value: ratio,
                  color: activeColor,
                  height: 7,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$currentCount/${challenge.targetCount}',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: activeColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: isCompleted
                ? OutlinedButton.icon(
                    onPressed: null,
                    icon: const Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: AppColors.success,
                    ),
                    label: Text(
                      challenge.cadence == ChallengeCadence.daily
                          ? 'Completed today'
                          : 'Completed this week',
                      style: const TextStyle(
                        color: AppColors.success,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                : FilledButton.icon(
                    onPressed: onLogStep,
                    style: FilledButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: Text(
                      challenge.targetCount == 1
                          ? 'Mark challenge complete'
                          : 'Log progress (+1)',
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
