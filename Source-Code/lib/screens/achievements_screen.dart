import 'package:material_ui/material_ui.dart';

import '../models/achievement.dart';
import '../providers/talkora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/motion.dart';
import '../widgets/progress_ring.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({
    super.key,
    required this.controller,
  });

  final TalkoraController controller;

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  AchievementCategory? _selectedCategory;
  bool _unlockedOnly = false;

  Future<void> _showBadgeDetail(
    BuildContext context,
    LearningAchievement badge,
  ) async {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final clamped = badge.current.clamp(0, badge.target);
    final remaining = (badge.target - clamped).clamp(0, badge.target);

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 6, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: (badge.isUnlocked ? badge.color : colors.outline)
                      .withValues(alpha: isDark ? 0.24 : 0.14),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: badge.isUnlocked
                        ? badge.color.withValues(alpha: 0.45)
                        : colors.outlineVariant,
                    width: 2,
                  ),
                ),
                child: Icon(
                  badge.isUnlocked ? Icons.check_rounded : badge.icon,
                  size: 32,
                  color: badge.isUnlocked
                      ? badge.color
                      : colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badge.tier.color.withValues(alpha: 0.14),
                  borderRadius: AppRadii.pillRadius,
                ),
                child: Text(
                  '${badge.tier.label.toUpperCase()} · ${badge.category.label.toUpperCase()}',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: badge.tier.color,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                badge.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                badge.description,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              SmoothProgressBar(
                value: badge.progressRatio,
                color: badge.isUnlocked ? badge.color : badge.tier.color,
                height: 8,
              ),
              const SizedBox(height: 8),
              Text(
                badge.isUnlocked
                    ? 'Badge unlocked! Great consistency.'
                    : '$clamped of ${badge.target} completed · $remaining more to unlock',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: badge.isUnlocked
                      ? badge.color
                      : colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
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

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final allBadges = widget.controller.learningAchievements;
        final unlockedTotal =
            allBadges.where((item) => item.isUnlocked).length;
        final bronzeDone = allBadges
            .where((b) => b.tier == AchievementTier.bronze && b.isUnlocked)
            .length;
        final silverDone = allBadges
            .where((b) => b.tier == AchievementTier.silver && b.isUnlocked)
            .length;
        final goldDone = allBadges
            .where((b) => b.tier == AchievementTier.gold && b.isUnlocked)
            .length;

        final filtered = allBadges.where((badge) {
          if (_selectedCategory != null && badge.category != _selectedCategory) {
            return false;
          }
          if (_unlockedOnly && !badge.isUnlocked) {
            return false;
          }
          return true;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Achievements'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: FilterChip(
                  selected: _unlockedOnly,
                  onSelected: (value) => setState(() => _unlockedOnly = value),
                  label: const Text('Unlocked'),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Container(
                  padding: const EdgeInsets.all(18),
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
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          shape: BoxShape.circle,
                        ),
                        child: ProgressRing(
                          progress: allBadges.isEmpty
                              ? 0
                              : unlockedTotal / allBadges.length,
                          label: '$unlockedTotal/${allBadges.length}',
                          sublabel: 'badges',
                          color: isDark
                              ? AppColors.accentGoldLight
                              : AppColors.accentGold,
                          size: 68,
                          strokeWidth: 6,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Your milestone badges',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Earn badges for finishing lessons, keeping streaks, and beating challenges.',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 12.5,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                _TierMiniCount(
                                  label: 'Bronze',
                                  count: bronzeDone,
                                ),
                                const SizedBox(width: 14),
                                _TierMiniCount(
                                  label: 'Silver',
                                  count: silverDone,
                                ),
                                const SizedBox(width: 14),
                                _TierMiniCount(
                                  label: 'Gold',
                                  count: goldDone,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _selectedCategory == null,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = null),
                    ),
                    const SizedBox(width: 8),
                    ...AchievementCategory.values.map(
                      (category) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(category.label),
                          selected: _selectedCategory == category,
                          onSelected: (_) => setState(() {
                            _selectedCategory = _selectedCategory == category
                                ? null
                                : category;
                          }),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: EmptyState(
                            icon: Icons.emoji_events_outlined,
                            title: 'No matching badges yet',
                            message: _unlockedOnly
                                ? 'Complete lessons, streaks, or challenges to unlock badges in this filter.'
                                : 'Try clearing the category filter to view all badges.',
                            actionLabel: 'Show all badges',
                            onAction: () => setState(() {
                              _selectedCategory = null;
                              _unlockedOnly = false;
                            }),
                          ),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                        children: [
                          LayoutBuilder(
                            builder: (context, constraints) {
                              const spacing = 12.0;
                              final cardWidth =
                                  (constraints.maxWidth - spacing) / 2;
                              return Wrap(
                                spacing: spacing,
                                runSpacing: spacing,
                                children: filtered.map((badge) {
                                  final clamped =
                                      badge.current.clamp(0, badge.target);
                                  final accent = badge.isUnlocked
                                      ? badge.color
                                      : colors.onSurfaceVariant;
                                  return SizedBox(
                                    width: cardWidth,
                                    child: PressableCard(
                                      onTap: () =>
                                          _showBadgeDetail(context, badge),
                                      padding: const EdgeInsets.all(14),
                                      color: badge.isUnlocked
                                          ? badge.color.withValues(
                                              alpha: isDark ? 0.14 : 0.06,
                                            )
                                          : colors.surface,
                                      borderColor: badge.isUnlocked
                                          ? badge.color.withValues(alpha: 0.36)
                                          : colors.outlineVariant,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                width: 38,
                                                height: 38,
                                                decoration: BoxDecoration(
                                                  color: accent.withValues(
                                                    alpha: isDark ? 0.22 : 0.12,
                                                  ),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: Icon(
                                                  badge.isUnlocked
                                                      ? Icons.check_rounded
                                                      : badge.icon,
                                                  size: 20,
                                                  color: accent,
                                                ),
                                              ),
                                              const Spacer(),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 7,
                                                  vertical: 2.5,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: badge.tier.color
                                                      .withValues(alpha: 0.14),
                                                  borderRadius:
                                                      AppRadii.pillRadius,
                                                ),
                                                child: Text(
                                                  badge.tier.label,
                                                  style: TextStyle(
                                                    fontSize: 9.5,
                                                    fontWeight: FontWeight.w800,
                                                    color: badge.tier.color,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 11),
                                          Text(
                                            badge.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            badge.description,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                              height: 1.3,
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          SmoothProgressBar(
                                            value: badge.progressRatio,
                                            color: badge.isUnlocked
                                                ? badge.color
                                                : badge.tier.color,
                                            height: 5,
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            badge.isUnlocked
                                                ? 'Unlocked'
                                                : '$clamped/${badge.target}',
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color: badge.isUnlocked
                                                  ? badge.color
                                                  : colors.onSurfaceVariant,
                                              fontWeight: FontWeight.w700,
                                            ),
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
      },
    );
  }
}

class _TierMiniCount extends StatelessWidget {
  const _TierMiniCount({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$count',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
