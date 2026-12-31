import 'package:material_ui/material_ui.dart';

import '../models/scenario.dart';
import '../providers/talkora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/category_badge.dart';
import '../widgets/motion.dart';

class QuickDrillScreen extends StatefulWidget {
  const QuickDrillScreen({
    super.key,
    required this.controller,
    required this.title,
    required this.drills,
  });

  final TalkoraController controller;
  final String title;
  final List<DrillItem> drills;

  @override
  State<QuickDrillScreen> createState() => _QuickDrillScreenState();
}

class _QuickDrillScreenState extends State<QuickDrillScreen> {
  int _index = 0;
  int? _selectedOption;
  bool _submitted = false;
  int _correctCount = 0;
  bool _completed = false;

  Future<void> _submit() async {
    if (_selectedOption == null || _submitted) return;
    final drill = widget.drills[_index];
    final isCorrect = _selectedOption == drill.correctIndex;
    setState(() {
      _submitted = true;
      if (isCorrect) _correctCount += 1;
    });
    await widget.controller.completeDrill(drill, correct: isCorrect);
  }

  void _next() {
    if (_index + 1 >= widget.drills.length) {
      setState(() => _completed = true);
      return;
    }
    setState(() {
      _index += 1;
      _selectedOption = null;
      _submitted = false;
    });
  }

  void _restart() {
    setState(() {
      _index = 0;
      _selectedOption = null;
      _submitted = false;
      _correctCount = 0;
      _completed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    if (widget.drills.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: const Center(child: Text('No drills available.')),
      );
    }

    final drill = widget.drills[_index];
    final progress = _completed ? 1.0 : (_index + 1) / widget.drills.length;
    final isCorrect = _selectedOption == drill.correctIndex;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SmoothProgressBar(
              value: progress,
              height: 4,
              color: colors.primary,
            ),
          ),
        ),
      ),
      body: AnimatedSwitcher(
        duration: AppDurations.smooth,
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.03),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: _completed
            ? Center(
                key: const ValueKey('done'),
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                        ),
                        child: Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.verified_outlined,
                            size: 36,
                            color: colors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        '$_correctCount / ${widget.drills.length} sharp picks',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Short drills build instincts so warm, clear phrasing comes out naturally.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.48,
                        ),
                      ),
                      const SizedBox(height: 26),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _restart,
                              icon: const Icon(Icons.replay_rounded, size: 17),
                              label: const Text('Run again'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: const Text('Done'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )
            : ListView(
                key: ValueKey('drill_$_index'),
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
                children: [
                  Row(
                    children: [
                      CategoryBadge(category: drill.category, compact: true),
                      const Spacer(),
                      Text(
                        '${_index + 1} of ${widget.drills.length}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.place_outlined,
                          size: 18,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            drill.situation,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurface,
                              fontWeight: FontWeight.w500,
                              height: 1.42,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    drill.prompt,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.32,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ...List.generate(drill.options.length, (i) {
                    final selected = _selectedOption == i;
                    final right = i == drill.correctIndex;

                    Color borderColor = colors.outlineVariant;
                    Color bgColor = colors.surface;
                    if (_submitted) {
                      if (right) {
                        borderColor = AppColors.success;
                        bgColor = AppColors.success
                            .withValues(alpha: isDark ? 0.16 : 0.08);
                      } else if (selected && !right) {
                        borderColor = AppColors.danger;
                        bgColor = AppColors.danger
                            .withValues(alpha: isDark ? 0.15 : 0.07);
                      }
                    } else if (selected) {
                      borderColor = colors.primary;
                      bgColor = colors.primary
                          .withValues(alpha: isDark ? 0.14 : 0.07);
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppRadii.lg),
                        onTap: _submitted
                            ? null
                            : () => setState(() => _selectedOption = i),
                        child: AnimatedContainer(
                          duration: AppDurations.fast,
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(AppRadii.lg),
                            border: Border.all(
                              color: borderColor,
                              width: selected || (_submitted && right) ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  drill.options[i],
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    height: 1.44,
                                    fontWeight: selected
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                  ),
                                ),
                              ),
                              if (_submitted && (right || selected)) ...[
                                const SizedBox(width: 8),
                                Icon(
                                  right
                                      ? Icons.check_circle_outline_rounded
                                      : Icons.highlight_off_rounded,
                                  size: 20,
                                  color: right
                                      ? AppColors.success
                                      : AppColors.danger,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  if (_submitted) ...[
                    const SizedBox(height: 8),
                    FadeSlideIn(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: (isCorrect ? AppColors.success : AppColors.warning)
                              .withValues(alpha: isDark ? 0.16 : 0.1),
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isCorrect
                                  ? 'Great instinct!'
                                  : 'Close — look at the highlighted choice:',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: isCorrect
                                    ? AppColors.success
                                    : AppColors.warning,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              drill.explanation,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                height: 1.44,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
      ),
      bottomNavigationBar: _completed
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: FilledButton(
                  onPressed: _selectedOption == null
                      ? null
                      : (_submitted ? _next : _submit),
                  child: Text(
                    _submitted
                        ? (_index + 1 >= widget.drills.length
                            ? 'View results'
                            : 'Next drill')
                        : 'Check answer',
                  ),
                ),
              ),
            ),
    );
  }
}
