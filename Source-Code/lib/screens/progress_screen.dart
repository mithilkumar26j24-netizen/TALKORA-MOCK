import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/auth_user.dart';
import '../models/lesson.dart';
import '../providers/talkora_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/metric_tile.dart';
import '../widgets/motion.dart';
import '../widgets/section_header.dart';
import 'profile_setup_screen.dart';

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
    LessonCategory selectedCategory = LessonCategory.everyday;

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

  void _openProfileEditor(BuildContext context) {
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        ProfileSetupScreen(
          controller: controller,
          isEditing: true,
        ),
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset progress?'),
        content: const Text(
          'This clears your completed lessons, practice history, streak, XP, and saved phrases on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.resetProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final progress = controller.progress;
    final user = controller.currentUser;
    final avgScore = progress.averageSessionScore.round();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
        children: [
          FadeSlideIn(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: colors.primary.withValues(alpha: 0.12),
                  child: Text(
                    progress.learnerName.isNotEmpty
                        ? progress.learnerName[0].toUpperCase()
                        : 'L',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        progress.learnerName,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      Text(
                        'Level ${progress.level} · ${Formatters.levelTitle(progress.level)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      if (user != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          user.provider == AuthProviderType.guest
                              ? 'Guest session (local)'
                              : '${user.email} · ${user.provider.label}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _openProfileEditor(context),
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  tooltip: 'Edit profile',
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          FadeSlideIn(
            delay: const Duration(milliseconds: 50),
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
          const SizedBox(height: 26),

          SectionHeader(
            title: 'Your learning focus',
            subtitle: '${progress.learningLevel.label} level',
            actionLabel: 'Edit',
            onAction: () => _openProfileEditor(context),
          ),
          const SizedBox(height: 12),
          PressableCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (progress.interests.isEmpty &&
                    progress.communicationGoals.isEmpty)
                  Text(
                    'Add your interests and communication goals to personalize your Talkora path.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.45,
                    ),
                  )
                else ...[
                  if (progress.interests.isNotEmpty) ...[
                    Text(
                      'Interests',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: progress.interests.map((interest) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(alpha: 0.1),
                            borderRadius: AppRadii.pillRadius,
                          ),
                          child: Text(
                            interest,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                  if (progress.interests.isNotEmpty &&
                      progress.communicationGoals.isNotEmpty)
                    const SizedBox(height: 14),
                  if (progress.communicationGoals.isNotEmpty) ...[
                    Text(
                      'Communication goals',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...progress.communicationGoals.map(
                      (goal) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle_outline_rounded,
                              size: 16,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                goal,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurface,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
          const SizedBox(height: 26),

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
                          Icon(category.icon, size: 17, color: category.color),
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
          const SizedBox(height: 26),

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
                children: List.generate(progress.savedPhrases.length, (i) {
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
                              onPressed: () => _copyPhrase(context, item.phrase),
                              icon: const Icon(Icons.copy_outlined, size: 18),
                              tooltip: 'Copy',
                              visualDensity: VisualDensity.compact,
                            ),
                            IconButton(
                              onPressed: () => controller.removePhrase(item.id),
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
          const SizedBox(height: 26),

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
                        if (i != progress.sessionHistory.take(8).length - 1)
                          const Divider(indent: 16, endIndent: 16),
                      ],
                    );
                  },
                ),
              ),
            ),
          const SizedBox(height: 26),

          const SectionHeader(
            title: 'Theme & preferences',
            subtitle: 'Tailor Talkora to your style and daily rhythm',
          ),
          const SizedBox(height: 12),
          PressableCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Color palette',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _PaletteSwatch(
                      label: 'Teal',
                      color: isDark ? AppColors.primaryLight : AppColors.primary,
                    ),
                    const SizedBox(width: 10),
                    _PaletteSwatch(
                      label: 'Coral',
                      color:
                          isDark ? AppColors.secondaryLight : AppColors.secondary,
                    ),
                    const SizedBox(width: 10),
                    _PaletteSwatch(
                      label: 'Amber',
                      color: isDark
                          ? AppColors.accentGoldLight
                          : AppColors.accentGold,
                    ),
                    const SizedBox(width: 10),
                    const _PaletteSwatch(
                      label: 'Slate',
                      color: AppColors.accentBlue,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Divider(),
                const SizedBox(height: 16),
                Text(
                  'Appearance',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.brightness_auto_outlined, size: 16),
                        label: Text('System'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_outlined, size: 16),
                        label: Text('Light'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_outlined, size: 16),
                        label: Text('Dark'),
                      ),
                    ],
                    selected: {progress.themeMode},
                    onSelectionChanged: (selection) =>
                        controller.setThemeMode(selection.first),
                  ),
                ),
                const SizedBox(height: 18),
                const Divider(),
                const SizedBox(height: 16),
                Text(
                  'Daily activity goal',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: AppConstants.dailyGoalOptions.map((goal) {
                    return ChoiceChip(
                      label: Text('$goal / day'),
                      selected: progress.dailyGoal == goal,
                      onSelected: (_) => controller.setDailyGoal(goal),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                const Divider(),
                const SizedBox(height: 6),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.logout_rounded,
                    color: colors.onSurfaceVariant,
                  ),
                  title: Text(
                    user?.provider == AuthProviderType.guest
                        ? 'Sign in or create account'
                        : 'Sign out',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    user?.provider == AuthProviderType.guest
                        ? 'Switch to an email or Google account'
                        : 'Return to the Talkora login screen',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => controller.signOut(),
                ),
                const Divider(),
                const SizedBox(height: 6),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.waving_hand_outlined,
                    color: colors.primary,
                  ),
                  title: const Text(
                    'View welcome screen',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('Revisit the Talkora intro screen'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => controller.reopenWelcome(),
                ),
                const Divider(),
                const SizedBox(height: 6),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.restart_alt_rounded,
                    color: AppColors.danger,
                  ),
                  title: const Text(
                    'Reset local progress',
                    style: TextStyle(
                      color: AppColors.danger,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text(
                    'Clears saved XP, streak, phrases, and history',
                  ),
                  onTap: () => _confirmReset(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaletteSwatch extends StatelessWidget {
  const _PaletteSwatch({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Container(
            height: 28,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(AppRadii.sm),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
