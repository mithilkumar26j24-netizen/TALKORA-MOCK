import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../theme/app_theme.dart';
import '../widgets/motion.dart';
import '../widgets/talkora_logo.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.onGetStarted,
  });

  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          // Soft ambient backdrop accents
          Positioned(
            top: -90,
            right: -70,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (isDark ? AppColors.primaryLight : AppColors.primary)
                    .withValues(alpha: isDark ? 0.08 : 0.07),
              ),
            ),
          ),
          Positioned(
            bottom: -110,
            left: -80,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (isDark ? AppColors.secondaryLight : AppColors.secondary)
                    .withValues(alpha: isDark ? 0.08 : 0.06),
              ),
            ),
          ),

          // Foreground content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
              child: Column(
                children: [
                  const Spacer(flex: 2),

                  // Brand logo
                  const FadeSlideIn(
                    offsetY: 16,
                    child: TalkoraLogo(size: 92),
                  ),
                  const SizedBox(height: 28),

                  // Wordmark
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 90),
                    child: Text(
                      AppConstants.appName,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Tagline pill
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 160),
                    child: Text(
                      AppConstants.appTagline,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.35,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Calm supporting copy
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 220),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: Text(
                        'Build calm, confident communication through guided lessons, real-world roleplays, and bite-sized daily practice.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.55,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Subtle 3-pillar highlights
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 290),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: AppRadii.cardRadius,
                        border: Border.all(color: colors.outlineVariant),
                        boxShadow: AppShadows.soft(theme.brightness),
                      ),
                      child: const Row(
                        children: [
                          Expanded(
                            child: _PillarItem(
                              icon: Icons.menu_book_outlined,
                              title: 'Learn',
                              subtitle: 'Guided steps',
                              color: AppColors.primary,
                            ),
                          ),
                          _PillarDivider(),
                          Expanded(
                            child: _PillarItem(
                              icon: Icons.forum_outlined,
                              title: 'Speak',
                              subtitle: 'Live roleplay',
                              color: AppColors.secondary,
                            ),
                          ),
                          _PillarDivider(),
                          Expanded(
                            child: _PillarItem(
                              icon: Icons.diversity_3_outlined,
                              title: 'Connect',
                              subtitle: 'Real clarity',
                              color: AppColors.accentGold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const Spacer(flex: 3),

                  // Primary CTA
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 360),
                    child: Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: FilledButton.icon(
                            onPressed: onGetStarted,
                            style: FilledButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppRadii.lg),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.1,
                              ),
                            ),
                            iconAlignment: IconAlignment.end,
                            icon: const Icon(Icons.arrow_forward_rounded, size: 20),
                            label: const Text('Get started'),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.lock_outline_rounded,
                              size: 13.5,
                              color: colors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Offline-first · Progress stays private on your device',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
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
        ],
      ),
    );
  }
}

class _PillarItem extends StatelessWidget {
  const _PillarItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final resolvedColor = isDark
        ? (color == AppColors.primary
            ? AppColors.primaryLight
            : color == AppColors.secondary
                ? AppColors.secondaryLight
                : AppColors.accentGoldLight)
        : color;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: resolvedColor.withValues(alpha: isDark ? 0.18 : 0.1),
            borderRadius: BorderRadius.circular(AppRadii.sm + 2),
          ),
          child: Icon(icon, size: 19, color: resolvedColor),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _PillarDivider extends StatelessWidget {
  const _PillarDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 44,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
  }
}
