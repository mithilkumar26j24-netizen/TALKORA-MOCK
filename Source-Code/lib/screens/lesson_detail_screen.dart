import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/lesson.dart';
import '../providers/talkora_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/category_badge.dart';
import '../widgets/phrase_card.dart';

class LessonDetailScreen extends StatefulWidget {
  const LessonDetailScreen({
    super.key,
    required this.controller,
    required this.lesson,
  });

  final TalkoraController controller;
  final Lesson lesson;

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  // 0..steps.length - 1: lesson steps; steps.length: quick check; steps.length + 1: summary
  int _pageIndex = 0;
  int? _selectedOption;
  bool _checkSubmitted = false;
  bool _firstTimeCompleted = false;
  bool _savedCompletion = false;

  int get _checkPageIndex => widget.lesson.steps.length;
  int get _summaryPageIndex => widget.lesson.steps.length + 1;
  int get _totalInteractivePages => widget.lesson.steps.length + 1;

  double get _progressRatio {
    if (_pageIndex >= _summaryPageIndex) return 1.0;
    return (_pageIndex + 1) / _totalInteractivePages;
  }

  Future<void> _copyPhrase(String phrase) async {
    await Clipboard.setData(ClipboardData(text: phrase));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied phrase to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _finishLesson() async {
    if (!_savedCompletion) {
      _savedCompletion = true;
      _firstTimeCompleted = await widget.controller.completeLesson(widget.lesson);
    }
    if (!mounted) return;
    setState(() => _pageIndex = _summaryPageIndex);
  }

  void _goNext() {
    if (_pageIndex < _checkPageIndex) {
      setState(() => _pageIndex += 1);
      return;
    }
    if (_pageIndex == _checkPageIndex) {
      if (!_checkSubmitted && _selectedOption != null) {
        setState(() => _checkSubmitted = true);
      } else if (_checkSubmitted) {
        _finishLesson();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final lesson = widget.lesson;
    final bookmarked = widget.controller.isLessonBookmarked(lesson.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          lesson.category.label,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              await widget.controller.toggleLessonBookmark(lesson.id);
              if (mounted) setState(() {});
            },
            icon: Icon(
              bookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: bookmarked ? AppColors.primary : null,
            ),
            tooltip: bookmarked ? 'Remove bookmark' : 'Bookmark lesson',
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: LinearProgressIndicator(
            value: _progressRatio,
            minHeight: 4,
            backgroundColor: colors.primary.withValues(alpha: 0.12),
          ),
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: _pageIndex < _checkPageIndex
            ? _buildStepView(context, lesson.steps[_pageIndex], _pageIndex)
            : _pageIndex == _checkPageIndex
                ? _buildCheckView(context, lesson.checkQuestion)
                : _buildSummaryView(context),
      ),
      bottomNavigationBar: _pageIndex == _summaryPageIndex
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to lessons'),
                ),
              ),
            )
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Row(
                  children: [
                    if (_pageIndex > 0) ...[
                      OutlinedButton(
                        onPressed: () => setState(() => _pageIndex -= 1),
                        child: const Text('Back'),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: FilledButton(
                        onPressed: _pageIndex == _checkPageIndex &&
                                _selectedOption == null
                            ? null
                            : _goNext,
                        child: Text(
                          _pageIndex < _checkPageIndex - 1
                              ? 'Next step'
                              : _pageIndex == _checkPageIndex - 1
                                  ? 'Try quick check'
                                  : _checkSubmitted
                                      ? 'Complete lesson'
                                      : 'Check answer',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStepView(BuildContext context, LessonStep step, int stepIndex) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final lesson = widget.lesson;

    return ListView(
      key: ValueKey('step_$stepIndex'),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        if (stepIndex == 0) ...[
          Row(
            children: [
              CategoryBadge(category: lesson.category, compact: true),
              const SizedBox(width: 8),
              Text(
                '${lesson.difficulty.label} · ${Formatters.minutesLabel(lesson.durationMinutes)}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            lesson.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            lesson.summary,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 18),
        ],
        Text(
          'STEP ${stepIndex + 1} OF ${lesson.steps.length}',
          style: theme.textTheme.labelSmall?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.7,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          step.title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          step.body,
          style: theme.textTheme.bodyLarge?.copyWith(height: 1.55),
        ),
        const SizedBox(height: 16),
        // Key takeaway banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.lightbulb_rounded,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Key takeaway',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      step.takeaway,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (step.comparison != null) ...[
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Phrasing shift',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ComparisonBlock(
                    label: 'Instead of',
                    text: step.comparison!.insteadOf,
                    color: AppColors.danger,
                    icon: Icons.close_rounded,
                  ),
                  const SizedBox(height: 10),
                  _ComparisonBlock(
                    label: 'Try saying',
                    text: step.comparison!.trySaying,
                    color: AppColors.success,
                    icon: Icons.check_rounded,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Why it works: ${step.comparison!.whyItWorks}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (step.keyPhrases.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text(
            'Phrases to keep handy',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          ...step.keyPhrases.map((phrase) {
            final saved = widget.controller.isPhraseSaved(phrase);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PhraseCard(
                phrase: phrase,
                saved: saved,
                onCopy: () => _copyPhrase(phrase),
                onToggleSave: () async {
                  await widget.controller.toggleSavedPhrase(
                    phrase: phrase,
                    context: lesson.title,
                    category: lesson.category.label,
                  );
                  if (mounted) setState(() {});
                },
              ),
            );
          }),
        ],
      ],
    );
  }

  Widget _buildCheckView(BuildContext context, LessonCheckQuestion question) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isCorrect = _selectedOption == question.correctIndex;

    return ListView(
      key: const ValueKey('check'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [
        Text(
          'QUICK CHECK',
          style: theme.textTheme.labelSmall?.copyWith(
            color: AppColors.secondary,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.7,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          question.prompt,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 18),
        ...List.generate(question.options.length, (index) {
          final selected = _selectedOption == index;
          final isRightOption = index == question.correctIndex;

          Color borderColor = colors.outlineVariant;
          Color bgColor = colors.surface;
          IconData? statusIcon;
          Color? statusColor;

          if (_checkSubmitted) {
            if (isRightOption) {
              borderColor = AppColors.success;
              bgColor = AppColors.success.withValues(alpha: 0.1);
              statusIcon = Icons.check_circle_rounded;
              statusColor = AppColors.success;
            } else if (selected && !isRightOption) {
              borderColor = AppColors.danger;
              bgColor = AppColors.danger.withValues(alpha: 0.08);
              statusIcon = Icons.cancel_rounded;
              statusColor = AppColors.danger;
            }
          } else if (selected) {
            borderColor = AppColors.primary;
            bgColor = AppColors.primary.withValues(alpha: 0.08);
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: _checkSubmitted
                  ? null
                  : () => setState(() => _selectedOption = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor, width: selected ? 1.8 : 1),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected
                            ? (statusColor ?? AppColors.primary)
                            : colors.surfaceContainerHighest,
                      ),
                      child: Text(
                        String.fromCharCode(65 + index),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: selected ? Colors.white : colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        question.options[index],
                        style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                      ),
                    ),
                    if (statusIcon != null) ...[
                      const SizedBox(width: 8),
                      Icon(statusIcon, color: statusColor, size: 20),
                    ],
                  ],
                ),
              ),
            ),
          );
        }),
        if (_checkSubmitted) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: (isCorrect ? AppColors.success : AppColors.warning)
                  .withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCorrect ? 'Spot on!' : 'Good try — here is the stronger pick:',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: isCorrect ? AppColors.success : AppColors.warning,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  question.explanation,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSummaryView(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final xpEarned = _firstTimeCompleted ? widget.lesson.xpReward : 10;

    return Center(
      key: const ValueKey('summary'),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.celebration_rounded,
                size: 42,
                color: AppColors.success,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _firstTimeCompleted ? 'Lesson complete!' : 'Great refresher!',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'You completed "${widget.lesson.title}" and kept your conversation streak moving.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.accentGold.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.bolt_rounded, color: AppColors.accentGold),
                  const SizedBox(width: 6),
                  Text(
                    '+$xpEarned XP earned',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.accentGold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComparisonBlock extends StatelessWidget {
  const _ComparisonBlock({
    required this.label,
    required this.text,
    required this.color,
    required this.icon,
  });

  final String label;
  final String text;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '"$text"',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        height: 1.38,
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
