import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/auth_user.dart';
import '../providers/talkora_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/motion.dart';
import '../widgets/section_header.dart';
import 'achievements_screen.dart';
import 'learning_history_screen.dart';
import 'notifications_screen.dart';
import 'profile_setup_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.controller,
    this.onNavigateTab,
  });

  final TalkoraController controller;
  final ValueChanged<int>? onNavigateTab;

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

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
        children: [
          FadeSlideIn(
            child: Text(
              'Profile',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Learner Identity Card
          FadeSlideIn(
            delay: const Duration(milliseconds: 40),
            child: PressableCard(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isDark
                            ? const [Color(0xFF1A7A7A), Color(0xFF0C3E40)]
                            : const [AppColors.primary, AppColors.primaryDeep],
                      ),
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                    ),
                    child: Text(
                      progress.learnerName.isNotEmpty
                          ? progress.learnerName[0].toUpperCase()
                          : 'L',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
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
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${progress.learningLevel.label} · ${Formatters.levelTitle(progress.level)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        if (user != null) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                user.provider == AuthProviderType.google
                                    ? Icons.verified_user_outlined
                                    : user.provider == AuthProviderType.guest
                                        ? Icons.person_outline_rounded
                                        : Icons.mail_outline_rounded,
                                size: 13.5,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  user.provider == AuthProviderType.guest
                                      ? 'Guest session (local)'
                                      : '${user.email} · ${user.provider.label}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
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
          ),
          const SizedBox(height: 24),

          // Learning Focus Card
          FadeSlideIn(
            delay: const Duration(milliseconds: 90),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                          'Add your interests and communication goals to tailor your recommended topics.',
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
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Theme & Daily Goal Preferences
          FadeSlideIn(
            delay: const Duration(milliseconds: 140),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Preferences',
                  subtitle: 'Customize appearance and daily rhythm',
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
                            color: isDark
                                ? AppColors.primaryLight
                                : AppColors.primary,
                          ),
                          const SizedBox(width: 10),
                          _PaletteSwatch(
                            label: 'Coral',
                            color: isDark
                                ? AppColors.secondaryLight
                                : AppColors.secondary,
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
                              icon: Icon(
                                Icons.brightness_auto_outlined,
                                size: 16,
                              ),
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
                      const SizedBox(height: 16),
                      const Divider(),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          Icons.notifications_none_rounded,
                          color: colors.primary,
                        ),
                        title: const Text(
                          'Reminders & notifications',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'Daily at ${controller.reminderPreferences.formattedTime}',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(
                          buildSmoothRoute<void>(
                            NotificationsScreen(
                              controller: controller,
                              onNavigateTab: onNavigateTab,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Account Actions
          FadeSlideIn(
            delay: const Duration(milliseconds: 180),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(title: 'Account'),
                const SizedBox(height: 12),
                PressableCard(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.emoji_events_outlined,
                          color: isDark
                              ? AppColors.accentGoldLight
                              : AppColors.accentGold,
                        ),
                        title: const Text(
                          'Achievements',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${controller.unlockedAchievementsCount} of ${controller.learningAchievements.length} badges unlocked',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(
                          buildSmoothRoute<void>(
                            AchievementsScreen(controller: controller),
                          ),
                        ),
                      ),
                      const Divider(indent: 16, endIndent: 16),
                      ListTile(
                        leading: Icon(
                          Icons.history_edu_outlined,
                          color: colors.primary,
                        ),
                        title: const Text(
                          'Learning history & notes',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${controller.learningHistory.length} logged · ${controller.sortedConversationNotes.length} notes',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(
                          buildSmoothRoute<void>(
                            LearningHistoryScreen(controller: controller),
                          ),
                        ),
                      ),
                      const Divider(indent: 16, endIndent: 16),
                      ListTile(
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
                      const Divider(indent: 16, endIndent: 16),
                      ListTile(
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
                      const Divider(indent: 16, endIndent: 16),
                      ListTile(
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
