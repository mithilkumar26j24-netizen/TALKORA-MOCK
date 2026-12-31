import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/qa_activity.dart';
import '../models/scenario.dart';
import '../providers/talkora_controller.dart';
import '../services/feedback_analyzer.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/category_badge.dart';
import '../widgets/motion.dart';
import '../widgets/progress_ring.dart';

class QaActivityScreen extends StatefulWidget {
  const QaActivityScreen({
    super.key,
    required this.controller,
    required this.title,
    required this.questions,
  });

  final TalkoraController controller;
  final String title;
  final List<QaQuestion> questions;

  @override
  State<QaActivityScreen> createState() => _QaActivityScreenState();
}

class _QaActivityScreenState extends State<QaActivityScreen> {
  final TextEditingController _answerController = TextEditingController();
  int _index = 0;
  bool _showHint = false;
  bool _completed = false;
  bool _submitting = false;
  int _xpEarnedTotal = 0;

  final Map<int, String> _answers = {};
  final Map<int, CommunicationFeedback> _feedbacks = {};
  final Map<int, bool> _submitted = {};

  QaQuestion get _currentQuestion => widget.questions[_index];
  int get _total => widget.questions.length;

  double get _progressRatio {
    if (_completed || _total == 0) return 1.0;
    return (_index + 1) / _total;
  }

  @override
  void initState() {
    super.initState();
    if (widget.questions.isNotEmpty) {
      _loadQuestionState(0);
    }
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  void _loadQuestionState(int targetIndex) {
    final existingDraft = _answers[targetIndex];
    if (existingDraft != null) {
      _answerController.text = existingDraft;
    } else {
      final saved = widget.controller.qaAttemptForQuestion(
        widget.questions[targetIndex].id,
      );
      _answerController.text = saved?.answer ?? '';
    }
    _answerController.selection = TextSelection.fromPosition(
      TextPosition(offset: _answerController.text.length),
    );
    _showHint = false;
  }

  int get _wordCount {
    final trimmed = _answerController.text.trim();
    if (trimmed.isEmpty) return 0;
    return trimmed
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .length;
  }

  Future<void> _submitAnswer() async {
    final text = _answerController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Write your answer first to receive feedback.'),
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    final feedback = FeedbackAnalyzer.analyzeReply(text);
    setState(() {
      _submitting = true;
      _answers[_index] = text;
      _feedbacks[_index] = feedback;
      _submitted[_index] = true;
    });

    final firstTime = await widget.controller.submitQaAnswer(
      question: _currentQuestion,
      answer: text,
      overallScore: feedback.overall,
    );

    if (!mounted) return;
    setState(() {
      _submitting = false;
      _xpEarnedTotal += firstTime ? AppConstants.xpPerQaAnswer : 5;
    });
  }

  void _reviseAnswer() {
    setState(() => _submitted[_index] = false);
  }

  void _goNext() {
    if (_index + 1 >= _total) {
      setState(() => _completed = true);
      return;
    }
    setState(() {
      _index += 1;
      _loadQuestionState(_index);
    });
  }

  void _goBack() {
    if (_index == 0) return;
    setState(() {
      _index -= 1;
      _loadQuestionState(_index);
    });
  }

  void _restart() {
    setState(() {
      _index = 0;
      _completed = false;
      _showHint = false;
      _xpEarnedTotal = 0;
      _answers.clear();
      _feedbacks.clear();
      _submitted.clear();
      _answerController.clear();
    });
  }

  Future<void> _copySample(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied sample answer to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  int get _sessionAverageScore {
    if (_feedbacks.isEmpty) return 0;
    final total = _feedbacks.values.fold<int>(0, (sum, f) => sum + f.overall);
    return (total / _feedbacks.length).round();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (widget.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: const Center(child: Text('No Q&A questions available.')),
      );
    }

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final isSubmitted = _submitted[_index] ?? false;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.title),
                Text(
                  _completed
                      ? 'Session summary'
                      : 'Question ${_index + 1} of $_total',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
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
            child: _completed
                ? _buildSummaryView(context)
                : _buildQuestionView(context, isSubmitted),
          ),
          bottomNavigationBar: _completed
              ? SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: _restart,
                          icon: const Icon(Icons.replay_rounded, size: 18),
                          label: const Text('Try again'),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Back to Practice'),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: Row(
                      children: [
                        if (_index > 0) ...[
                          OutlinedButton(
                            onPressed: _goBack,
                            child: const Text('Back'),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _submitting
                                ? null
                                : (isSubmitted ? _goNext : _submitAnswer),
                            icon: Icon(
                              isSubmitted
                                  ? (_index + 1 >= _total
                                      ? Icons.insights_outlined
                                      : Icons.arrow_forward_rounded)
                                  : Icons.check_rounded,
                              size: 18,
                            ),
                            label: Text(
                              isSubmitted
                                  ? (_index + 1 >= _total
                                      ? 'View summary'
                                      : 'Next question')
                                  : 'Submit & get feedback',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }

  Widget _buildQuestionView(BuildContext context, bool isSubmitted) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final question = _currentQuestion;
    final feedback = _feedbacks[_index];
    final savedSample = widget.controller.isPhraseSaved(question.sampleAnswer);

    return ListView(
      key: ValueKey('qa_$_index'),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            CategoryBadge(category: question.category, compact: true),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: isDark ? 0.18 : 0.1),
                borderRadius: AppRadii.pillRadius,
              ),
              child: Text(
                question.focusSkill,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                ),
              ),
            ),
            Text(
              question.difficulty.label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Situation & Question Card
        PressableCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SITUATION',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                question.situation,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 14),
              const Divider(),
              const SizedBox(height: 14),
              Text(
                question.question,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.28,
                ),
              ),
              const SizedBox(height: 12),
              ActionChip(
                avatar: Icon(
                  _showHint
                      ? Icons.lightbulb_rounded
                      : Icons.lightbulb_outline_rounded,
                  size: 16,
                  color: colors.primary,
                ),
                label: Text(_showHint ? 'Hide hint' : 'Show hint'),
                onPressed: () => setState(() => _showHint = !_showHint),
              ),
              if (_showHint) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(
                      alpha: isDark ? 0.14 : 0.07,
                    ),
                    borderRadius: BorderRadius.circular(AppRadii.md),
                  ),
                  child: Text(
                    question.coachingHint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurface,
                      height: 1.42,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Answer Input Card
        PressableCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Your answer',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  if (isSubmitted)
                    TextButton.icon(
                      onPressed: _reviseAnswer,
                      icon: const Icon(Icons.edit_outlined, size: 15),
                      label: const Text('Revise'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _answerController,
                enabled: !isSubmitted,
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Write what you would actually say in this moment...',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$_wordCount ${_wordCount == 1 ? 'word' : 'words'} · +${AppConstants.xpPerQaAnswer} XP on first answer',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),

        if (isSubmitted && feedback != null) ...[
          const SizedBox(height: 16),
          FadeSlideIn(
            child: _QaFeedbackCard(
              feedback: feedback,
              tip: question.feedbackTip,
            ),
          ),
          const SizedBox(height: 14),
          FadeSlideIn(
            delay: const Duration(milliseconds: 60),
            child: PressableCard(
              borderColor: colors.primary.withValues(alpha: 0.25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.auto_awesome_outlined,
                        size: 16,
                        color: colors.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Sample strong answer',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colors.primary,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _copySample(question.sampleAnswer),
                        tooltip: 'Copy sample answer',
                        icon: Icon(
                          Icons.copy_outlined,
                          size: 18,
                          color: colors.onSurfaceVariant,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                      IconButton(
                        onPressed: () => widget.controller.toggleSavedPhrase(
                          phrase: question.sampleAnswer,
                          context: 'Q&A: ${question.focusSkill}',
                          category: question.category.label,
                        ),
                        tooltip: savedSample
                            ? 'Remove from phrasebook'
                            : 'Save to phrasebook',
                        icon: Icon(
                          savedSample
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          size: 19,
                          color: savedSample
                              ? colors.primary
                              : colors.onSurfaceVariant,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '"${question.sampleAnswer}"',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 1.46,
                    ),
                  ),
                ],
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
    final gold = isDark ? AppColors.accentGoldLight : AppColors.accentGold;
    final avgScore = _sessionAverageScore;

    return ListView(
      key: const ValueKey('qa_summary'),
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
      children: [
        Center(
          child: ProgressRing(
            progress: avgScore / 100,
            label: '$avgScore',
            sublabel: 'avg score',
            color: avgScore >= 80 ? AppColors.success : colors.primary,
            size: 100,
            strokeWidth: 8,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          Formatters.scoreLabel(avgScore),
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'You answered ${_feedbacks.length} of $_total conversation questions and received tailored feedback.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              color: gold.withValues(alpha: isDark ? 0.18 : 0.12),
              borderRadius: AppRadii.pillRadius,
              border: Border.all(color: gold.withValues(alpha: 0.28)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.bolt_outlined, color: gold, size: 18),
                const SizedBox(width: 6),
                Text(
                  '+$_xpEarnedTotal XP earned',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: gold,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Question breakdown',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        ...List.generate(_total, (i) {
          final q = widget.questions[i];
          final f = _feedbacks[i];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: PressableCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          q.focusSkill,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          q.question,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    f != null ? '${f.overall}' : '—',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: f != null && f.overall >= 80
                          ? AppColors.success
                          : colors.primary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _QaFeedbackCard extends StatelessWidget {
  const _QaFeedbackCard({
    required this.feedback,
    required this.tip,
  });

  final CommunicationFeedback feedback;
  final String tip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final scoreColor = feedback.overall >= 80
        ? AppColors.success
        : feedback.overall >= 65
            ? colors.primary
            : AppColors.warning;

    return PressableCard(
      borderColor: scoreColor.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ProgressRing(
                progress: feedback.overall / 100,
                label: '${feedback.overall}',
                sublabel: 'score',
                color: scoreColor,
                size: 66,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Formatters.scoreLabel(feedback.overall),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scoreColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      feedback.summary,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurface,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MiniScore(
                  label: 'Clarity',
                  score: feedback.clarity,
                  color: isDark ? AppColors.primaryLight : AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniScore(
                  label: 'Empathy',
                  score: feedback.empathy,
                  color:
                      isDark ? AppColors.secondaryLight : AppColors.secondary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniScore(
                  label: 'Confidence',
                  score: feedback.confidence,
                  color: isDark
                      ? AppColors.accentGoldLight
                      : AppColors.accentGold,
                ),
              ),
            ],
          ),
          if (feedback.detectedFillers.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: feedback.detectedFillers.map((word) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(
                      alpha: isDark ? 0.2 : 0.12,
                    ),
                    borderRadius: AppRadii.pillRadius,
                  ),
                  child: Text(
                    'Filler: "$word"',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.warning,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 14),
          ...feedback.strengths.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 16,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurface,
                        height: 1.38,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          ...feedback.improvements.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.tips_and_updates_outlined,
                    size: 16,
                    color: isDark
                        ? AppColors.accentGoldLight
                        : AppColors.accentGold,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.38,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest.withValues(
                alpha: isDark ? 0.55 : 0.72,
              ),
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: Text(
              'Key takeaway: $tip',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w500,
                height: 1.38,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniScore extends StatelessWidget {
  const _MiniScore({
    required this.label,
    required this.score,
    required this.color,
  });

  final String label;
  final int score;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Text(
              '$score',
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        SmoothProgressBar(
          value: score / 100,
          color: color,
          height: 5,
        ),
      ],
    );
  }
}
