import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/lesson.dart';
import '../providers/talkora_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/metric_tile.dart';
import '../widgets/motion.dart';
import '../widgets/section_header.dart';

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

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
        children: [
          FadeSlideIn(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Progress',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Track your consistency, mastery, and go-to communication phrases.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          FadeSlideIn(
            delay: const Duration(milliseconds: 40),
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
          const SizedBox(height: 16),

          FadeSlideIn(
            delay: const Duration(milliseconds: 80),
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
          const SizedBox(height: 24),

          FadeSlideIn(
            delay: const Duration(milliseconds: 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Skill mastery',
                  subtitle: 'Grows as you complete lessons and roleplays',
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

          FadeSlideIn(
            delay: const Duration(milliseconds: 160),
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

          FadeSlideIn(
            delay: const Duration(milliseconds: 200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Recent practice sessions',
                  subtitle: 'Scores from completed roleplays',
                ),
                const SizedBox(height: 12),
                if (progress.sessionHistory.isEmpty)
                  const EmptyState(
                    icon: Icons.history_rounded,
                    title: 'No sessions yet',
                    message:
                        'Complete a roleplay in Practice to track clarity, empathy, and confidence.',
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
