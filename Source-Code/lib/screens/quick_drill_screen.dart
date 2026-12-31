import 'package:material_ui/material_ui.dart';

import '../models/scenario.dart';
import '../providers/talkora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/category_badge.dart';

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
        title: Text(
          widget.title,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 4,
            backgroundColor: colors.primary.withValues(alpha: 0.12),
          ),
        ),
      ),
      body: _completed
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.verified_rounded,
                        size: 42,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      '$_correctCount / ${widget.drills.length} sharp picks!',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Quick drills build instincts so better phrasing comes out naturally in the moment.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _restart,
                            icon: const Icon(Icons.replay_rounded, size: 18),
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
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              children: [
                Row(
                  children: [
                    CategoryBadge(category: drill.category, compact: true),
                    const Spacer(),
                    Text(
                      '${_index + 1} of ${widget.drills.length}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.place_outlined,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          drill.situation,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  drill.prompt,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 18),
                ...List.generate(drill.options.length, (i) {
                  final selected = _selectedOption == i;
                  final right = i == drill.correctIndex;

                  Color borderColor = colors.outlineVariant;
                  Color bgColor = colors.surface;
                  if (_submitted) {
                    if (right) {
                      borderColor = AppColors.success;
                      bgColor = AppColors.success.withValues(alpha: 0.1);
                    } else if (selected && !right) {
                      borderColor = AppColors.danger;
                      bgColor = AppColors.danger.withValues(alpha: 0.08);
                    }
                  } else if (selected) {
                    borderColor = AppColors.primary;
                    bgColor = AppColors.primary.withValues(alpha: 0.08);
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: _submitted
                          ? null
                          : () => setState(() => _selectedOption = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: borderColor,
                            width: selected ? 1.8 : 1,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                drill.options[i],
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  height: 1.4,
                                  fontWeight:
                                      selected ? FontWeight.w600 : FontWeight.w400,
                                ),
                              ),
                            ),
                            if (_submitted && (right || selected)) ...[
                              const SizedBox(width: 8),
                              Icon(
                                right
                                    ? Icons.check_circle_rounded
                                    : Icons.cancel_rounded,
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
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: (isCorrect ? AppColors.success : AppColors.warning)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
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
                        const SizedBox(height: 4),
                        Text(
                          drill.explanation,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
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
