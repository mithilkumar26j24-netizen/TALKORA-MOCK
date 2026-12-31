import 'package:material_ui/material_ui.dart';

import '../models/scenario.dart';
import '../providers/talkora_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/category_badge.dart';
import 'quick_drill_screen.dart';
import 'roleplay_screen.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key, required this.controller});

  final TalkoraController controller;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  int _modeIndex = 0; // 0 = Roleplays, 1 = Quick Drills

  void _openScenario(RoleplayScenario scenario) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RoleplayScreen(
          controller: widget.controller,
          scenario: scenario,
        ),
      ),
    );
  }

  void _openDrillSet({DrillType? type}) {
    final items = type == null
        ? widget.controller.drills
        : widget.controller.drills.where((d) => d.type == type).toList();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuickDrillScreen(
          controller: widget.controller,
          title: type?.label ?? 'Mixed Quick Drills',
          drills: items,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Interactive Practice',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Rehearse real conversations or train sharp reflexes with instant feedback.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(
                        value: 0,
                        icon: Icon(Icons.forum_outlined, size: 18),
                        label: Text('Roleplays'),
                      ),
                      ButtonSegment(
                        value: 1,
                        icon: Icon(Icons.bolt_outlined, size: 18),
                        label: Text('Quick Drills'),
                      ),
                    ],
                    selected: {_modeIndex},
                    onSelectionChanged: (selection) =>
                        setState(() => _modeIndex = selection.first),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _modeIndex == 0
                ? _buildRoleplays(context)
                : _buildDrills(context),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleplays(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final scenarios = widget.controller.scenarios;

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      itemCount: scenarios.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final scenario = scenarios[index];
        final attempts = widget.controller.progress.sessionHistory
            .where((s) => s.scenarioId == scenario.id)
            .toList();
        final bestScore = attempts.isEmpty
            ? null
            : attempts
                .map((e) => e.overallScore)
                .reduce((a, b) => a > b ? a : b);

        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _openScenario(scenario),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CategoryBadge(category: scenario.category, compact: true),
                      const SizedBox(width: 8),
                      Text(
                        scenario.difficulty.label,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      if (bestScore != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Best $bestScore',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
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
                  const SizedBox(height: 4),
                  Text(
                    scenario.subtitle,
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
                            scenario.category.color.withValues(alpha: 0.16),
                        child: Text(
                          scenario.partnerName[0],
                          style: TextStyle(
                            color: scenario.category.color,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${scenario.partnerName} · ${scenario.setting}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '+${scenario.xpReward} XP',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.accentGold,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDrills(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final doneCount = widget.controller.completedDrillsCount;
    final totalCount = widget.controller.drills.length;

    const icons = {
      DrillType.reframe: Icons.auto_fix_high_rounded,
      DrillType.fillerBuster: Icons.graphic_eq_rounded,
      DrillType.openQuestion: Icons.help_outline_rounded,
      DrillType.toneCheck: Icons.tune_rounded,
    };

    const accents = {
      DrillType.reframe: AppColors.primary,
      DrillType.fillerBuster: AppColors.secondary,
      DrillType.openQuestion: AppColors.accentBlue,
      DrillType.toneCheck: AppColors.accentPlum,
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.secondary, Color(0xFFC4513A)],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$doneCount/$totalCount DRILLS MASTERED',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      '2-minute warm-up',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Run through all phrasing, tone, and listening challenges.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.88),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: () => _openDrillSet(),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFFC4513A),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Start mixed set'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...DrillType.values.map((type) {
          final group =
              widget.controller.drills.where((d) => d.type == type).toList();
          final mastered = group
              .where((d) => widget.controller.isDrillCompleted(d.id))
              .length;
          final accent = accents[type] ?? AppColors.primary;
          final icon = icons[type] ?? Icons.bolt_rounded;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _openDrillSet(type: type),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(icon, color: accent),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              type.label,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              type.description,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: LinearProgressIndicator(
                                    value: group.isEmpty
                                        ? 0
                                        : mastered / group.length,
                                    borderRadius: BorderRadius.circular(999),
                                    minHeight: 5,
                                    backgroundColor:
                                        accent.withValues(alpha: 0.15),
                                    valueColor:
                                        AlwaysStoppedAnimation<Color>(accent),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  '$mastered/${group.length}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: accent,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 4),
        Text(
          'Tip: Saying your chosen line aloud helps lock natural rhythm into memory (${Formatters.minutesLabel(1)} habit).',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }
}
