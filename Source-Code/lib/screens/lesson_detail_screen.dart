import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/lesson.dart';
import '../providers/talkora_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/category_badge.dart';
import '../widgets/motion.dart';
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
  int _pageIndex = 0;
  int? _selectedOption;
  bool _checkSubmitted = false;
  bool _firstTimeCompleted = false;
  bool _savedCompletion = false;
  bool _showExplanations = true;

  ExampleConversation? get _example =>
      widget.controller.exampleConversationForLesson(widget.lesson.id);
  bool get _hasExample => _example != null;

  int get _examplePageIndex => widget.lesson.steps.length;
  int get _checkPageIndex =>
      widget.lesson.steps.length + (_hasExample ? 1 : 0);
  int get _summaryPageIndex => _checkPageIndex + 1;
  int get _totalInteractivePages => _checkPageIndex + 1;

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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lesson.track.label),
            Text(
              lesson.category.label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () async {
              await widget.controller.toggleLessonBookmark(lesson.id);
              if (mounted) setState(() {});
            },
            icon: Icon(
              bookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: bookmarked ? colors.primary : null,
            ),
            tooltip: bookmarked ? 'Remove bookmark' : 'Bookmark lesson',
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SmoothProgressBar(
              value: _progressRatio,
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
        child: _pageIndex < widget.lesson.steps.length
            ? _buildStepView(context, lesson.steps[_pageIndex], _pageIndex)
            : (_hasExample && _pageIndex == _examplePageIndex)
                ? _buildExampleConversationView(context, _example!)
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
                          _pageIndex < widget.lesson.steps.length - 1
                              ? 'Next step'
                              : (_hasExample &&
                                      _pageIndex ==
                                          widget.lesson.steps.length - 1)
                                  ? 'Example conversation'
                                  : _pageIndex < _checkPageIndex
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
    final isDark = theme.brightness == Brightness.dark;
    final lesson = widget.lesson;

    return ListView(
      key: ValueKey('step_$stepIndex'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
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
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            lesson.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.45,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            lesson.summary,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
        ],
        Text(
          'STEP ${stepIndex + 1} OF ${lesson.steps.length}',
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.primary,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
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
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: colors.primary.withValues(alpha: isDark ? 0.14 : 0.08),
            borderRadius: BorderRadius.circular(AppRadii.lg),
            border: Border.all(
              color: colors.primary.withValues(alpha: isDark ? 0.3 : 0.18),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                size: 20,
                color: colors.primary,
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
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      step.takeaway,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.4,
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
          PressableCard(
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
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
        if (step.keyPhrases.isNotEmpty) ...[
          const SizedBox(height: 20),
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
    final isDark = theme.brightness == Brightness.dark;
    final isCorrect = _selectedOption == question.correctIndex;

    return ListView(
      key: const ValueKey('check'),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
      children: [
        Text(
          'QUICK CHECK',
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.secondary,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          question.prompt,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.32,
          ),
        ),
        const SizedBox(height: 20),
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
              bgColor = AppColors.success.withValues(alpha: isDark ? 0.16 : 0.08);
              statusIcon = Icons.check_circle_outline_rounded;
              statusColor = AppColors.success;
            } else if (selected && !isRightOption) {
              borderColor = AppColors.danger;
              bgColor = AppColors.danger.withValues(alpha: isDark ? 0.15 : 0.07);
              statusIcon = Icons.highlight_off_rounded;
              statusColor = AppColors.danger;
            }
          } else if (selected) {
            borderColor = colors.primary;
            bgColor = colors.primary.withValues(alpha: isDark ? 0.14 : 0.07);
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadii.lg),
              onTap: _checkSubmitted
                  ? null
                  : () => setState(() => _selectedOption = index),
              child: AnimatedContainer(
                duration: AppDurations.fast,
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  border: Border.all(
                    color: borderColor,
                    width: selected || (_checkSubmitted && isRightOption)
                        ? 1.5
                        : 1,
                  ),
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
                            ? (statusColor ?? colors.primary)
                            : colors.surfaceContainerHighest,
                      ),
                      child: Text(
                        String.fromCharCode(65 + index),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? (isDark && statusColor == null
                                  ? AppColors.darkBackground
                                  : Colors.white)
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        question.options[index],
                        style: theme.textTheme.bodyMedium?.copyWith(height: 1.44),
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
                    isCorrect ? 'Spot on!' : 'Good try — here is the stronger pick:',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: isCorrect ? AppColors.success : AppColors.warning,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    question.explanation,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.46),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildExampleConversationView(
    BuildContext context,
    ExampleConversation example,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final lesson = widget.lesson;
    final firstColor = isDark ? AppColors.primaryLight : AppColors.primary;
    final secondColor = isDark ? AppColors.secondaryLight : AppColors.secondary;

    return ListView(
      key: const ValueKey('example_conversation'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'EXAMPLE CONVERSATION',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () =>
                  setState(() => _showExplanations = !_showExplanations),
              icon: Icon(
                _showExplanations
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 16,
              ),
              label: Text(_showExplanations ? 'Hide notes' : 'Show notes'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'See it in action',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          example.setting,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _SpeakerBadge(
              label: example.firstSpeakerRole,
              color: firstColor,
            ),
            _SpeakerBadge(
              label: example.secondSpeakerRole,
              color: secondColor,
            ),
          ],
        ),
        const SizedBox(height: 18),
        ...example.lines.map((line) {
          final isFirst = line.isFirstSpeaker;
          final accent = isFirst ? firstColor : secondColor;
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Align(
              alignment:
                  isFirst ? Alignment.centerLeft : Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: 0.94,
                child: Column(
                  crossAxisAlignment: isFirst
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: isDark ? 0.16 : 0.08),
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(AppRadii.lg),
                          topRight: const Radius.circular(AppRadii.lg),
                          bottomLeft:
                              Radius.circular(isFirst ? 4 : AppRadii.lg),
                          bottomRight:
                              Radius.circular(isFirst ? AppRadii.lg : 4),
                        ),
                        border: Border.all(
                          color: accent.withValues(alpha: isDark ? 0.3 : 0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            line.speaker,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: accent,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '"${line.text}"',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              height: 1.46,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_showExplanations) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHighest.withValues(
                            alpha: isDark ? 0.55 : 0.7,
                          ),
                          borderRadius: BorderRadius.circular(AppRadii.sm + 2),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.lightbulb_outline_rounded,
                              size: 14,
                              color: colors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                line.explanation,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  height: 1.38,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }),
        if (example.usefulPhrases.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            'Useful phrases from this conversation',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Copy or bookmark any line straight into your phrasebook.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          ...example.usefulPhrases.map(
            (phrase) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PhraseCard(
                phrase: phrase,
                subtitle: lesson.title,
                saved: widget.controller.isPhraseSaved(phrase),
                onCopy: () => _copyPhrase(phrase),
                onToggleSave: () async {
                  await widget.controller.toggleSavedPhrase(
                    phrase: phrase,
                    context: 'Example: ${lesson.title}',
                    category: lesson.category.label,
                  );
                  if (mounted) setState(() {});
                },
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSummaryView(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final xpEarned = _firstTimeCompleted ? widget.lesson.xpReward : 10;
    final gold = isDark ? AppColors.accentGoldLight : AppColors.accentGold;

    return Center(
      key: const ValueKey('summary'),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: FadeSlideIn(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 36,
                    color: AppColors.success,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                _firstTimeCompleted ? 'Lesson complete' : 'Great refresher',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'You finished "${widget.lesson.title}" and kept your daily streak growing.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.48,
                ),
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: isDark ? 0.18 : 0.12),
                  borderRadius: AppRadii.pillRadius,
                  border: Border.all(color: gold.withValues(alpha: 0.28)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bolt_outlined, color: gold, size: 19),
                    const SizedBox(width: 6),
                    Text(
                      '+$xpEarned XP earned',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: gold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.14 : 0.07),
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                    color: color,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '"$text"',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        height: 1.4,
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

class _SpeakerBadge extends StatelessWidget {
  const _SpeakerBadge({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.18 : 0.1),
        borderRadius: AppRadii.pillRadius,
        border: Border.all(color: color.withValues(alpha: 0.24)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
