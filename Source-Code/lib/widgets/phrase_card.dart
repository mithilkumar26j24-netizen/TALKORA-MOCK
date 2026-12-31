import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class PhraseCard extends StatelessWidget {
  const PhraseCard({
    super.key,
    required this.phrase,
    this.subtitle,
    this.saved = false,
    this.onToggleSave,
    this.onCopy,
  });

  final String phrase;
  final String? subtitle;
  final bool saved;
  final VoidCallback? onToggleSave;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = saved ? colors.primary : colors.outline;

    return AnimatedContainer(
      duration: AppDurations.fast,
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: BoxDecoration(
        color: saved
            ? colors.primary.withValues(alpha: 0.06)
            : colors.surface,
        borderRadius: BorderRadius.circular(AppRadii.md + 2),
        border: Border.all(
          color: saved
              ? colors.primary.withValues(alpha: 0.35)
              : colors.outlineVariant,
        ),
        boxShadow: AppShadows.soft(theme.brightness),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 3,
            height: subtitle != null && subtitle!.isNotEmpty ? 40 : 24,
            margin: const EdgeInsets.only(right: 12, top: 2),
            decoration: BoxDecoration(
              color: accent,
              borderRadius: AppRadii.pillRadius,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '"$phrase"',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.42,
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onCopy != null)
            IconButton(
              onPressed: onCopy,
              tooltip: 'Copy phrase',
              icon: Icon(
                Icons.copy_outlined,
                size: 18,
                color: colors.onSurfaceVariant,
              ),
              visualDensity: VisualDensity.compact,
            ),
          if (onToggleSave != null)
            IconButton(
              onPressed: onToggleSave,
              tooltip: saved ? 'Remove from phrasebook' : 'Save to phrasebook',
              icon: Icon(
                saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                size: 20,
                color: saved ? colors.primary : colors.onSurfaceVariant,
              ),
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
    );
  }
}
