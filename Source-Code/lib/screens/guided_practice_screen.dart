import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/guided_practice.dart';
import '../models/scenario.dart';
import '../providers/talkora_controller.dart';
import '../services/feedback_analyzer.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/category_badge.dart';
import '../widgets/motion.dart';
import '../widgets/progress_ring.dart';

class GuidedPracticeScreen extends StatefulWidget {
  const GuidedPracticeScreen({
    super.key,
    required this.controller,
    required this.conversation,
  });

  final TalkoraController controller;
  final GuidedConversation conversation;

  @override
  State<GuidedPracticeScreen> createState() => _GuidedPracticeScreenState();
}

class _GuidedPracticeScreenState extends State<GuidedPracticeScreen> {
  final TextEditingController _composerController = TextEditingController();
  int _stepIndex = 0;
  bool _showSamples = true;
  bool _finished = false;
  bool _firstTimeCompleted = false;
  bool _savedCompletion = false;

  final Map<int, String> _drafts = {};
  final Map<int, CommunicationFeedback> _feedbacks = {};

  int get _totalSteps => widget.conversation.steps.length;
  GuidedPromptStep get _currentStep => widget.conversation.steps[_stepIndex];

  double get _progressRatio {
    if (_finished) return 1.0;
    return (_stepIndex + 1) / _totalSteps;
  }

  @override
  void dispose() {
    _composerController.dispose();
    super.dispose();
  }

  void _syncComposerToStep(int index) {
    final text = _drafts[index] ?? '';
    _composerController.text = text;
    _composerController.selection = TextSelection.fromPosition(
      TextPosition(offset: text.length),
    );
  }

  void _saveCurrentDraft() {
    _drafts[_stepIndex] = _composerController.text.trim();
  }

  void _insertText(String text) {
    setState(() {
      _composerController.text = text;
      _composerController.selection = TextSelection.fromPosition(
        TextPosition(offset: text.length),
      );
      _drafts[_stepIndex] = text;
      _feedbacks.remove(_stepIndex);
    });
  }

  void _analyzeReply() {
    final text = _composerController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Write a response, tap a sentence starter, or pick a sample draft first.',
          ),
        ),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _drafts[_stepIndex] = text;
      _feedbacks[_stepIndex] = FeedbackAnalyzer.analyzeReply(text);
    });
  }

  Future<void> _copyText(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied response to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _goNext() async {
    _saveCurrentDraft();
    if (_stepIndex < _totalSteps - 1) {
      setState(() {
        _stepIndex += 1;
        _syncComposerToStep(_stepIndex);
      });
      return;
    }
    if (!_savedCompletion) {
      _savedCompletion = true;
      _firstTimeCompleted = await widget.controller.completeGuidedConversation(
        widget.conversation,
      );
    }
    if (!mounted) return;
    setState(() => _finished = true);
  }

  void _goBack() {
    if (_stepIndex == 0) return;
    _saveCurrentDraft();
    setState(() {
      _stepIndex -= 1;
      _syncComposerToStep(_stepIndex);
    });
  }

  void _restart() {
    setState(() {
      _stepIndex = 0;
      _finished = false;
      _savedCompletion = false;
      _firstTimeCompleted = false;
      _drafts.clear();
      _feedbacks.clear();
      _composerController.clear();
    });
  }

  int? get _averageScore {
    if (_feedbacks.isEmpty) return null;
    final sum = _feedbacks.values.fold<int>(0, (acc, f) => acc + f.overall);
    return (sum / _feedbacks.length).round();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final conversation = widget.conversation;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(conversation.title),
                Text(
                  _finished
                      ? 'Practice complete'
                      : 'Step ${_stepIndex + 1} of $_totalSteps · ${_currentStep.stageLabel.split('·').last.trim()}',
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
                  color: conversation.category.color,
                ),
              ),
            ),
          ),
          body: AnimatedSwitcher(
            duration: AppDurations.smooth,
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: _finished
                ? _buildSummaryView(context)
                : _buildStepView(context),
          ),
          bottomNavigationBar: _finished
              ? SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: _restart,
                          icon: const Icon(Icons.replay_rounded, size: 18),
                          label: const Text('Practice again'),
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
                        if (_stepIndex > 0) ...[
                          OutlinedButton(
                            onPressed: _goBack,
                            child: const Text('Back'),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _goNext,
                            icon: Icon(
                              _stepIndex < _totalSteps - 1
                                  ? Icons.arrow_forward_rounded
                                  : Icons.check_rounded,
                              size: 18,
                            ),
                            label: Text(
                              _stepIndex < _totalSteps - 1
                                  ? 'Next question'
                                  : 'Finish practice',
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

  Widget _buildStepView(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final conversation = widget.conversation;
    final step = _currentStep;
    final feedback = _feedbacks[_stepIndex];
    final wordCount = _composerController.text
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;

    return ListView(
      key: ValueKey('guided_step_$_stepIndex'),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
      children: [
        // Setting & Category Header
        Row(
          children: [
            CategoryBadge(category: conversation.category, compact: true),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                conversation.setting,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Partner Guided Question Card
        PressableCard(
          color: conversation.category.color
              .withValues(alpha: isDark ? 0.16 : 0.08),
          borderColor: conversation.category.color
              .withValues(alpha: isDark ? 0.32 : 0.2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: conversation.category.color
                        .withValues(alpha: isDark ? 0.26 : 0.16),
                    child: Text(
                      conversation.partnerName[0],
                      style: TextStyle(
                        color: conversation.category.color,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Text(
                    '${conversation.partnerName} asks',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: conversation.category.color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '"${step.partnerPrompt}"',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.38,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Coaching Hint
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest.withValues(
              alpha: isDark ? 0.55 : 0.72,
            ),
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                size: 17,
                color: colors.primary,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Guided tip',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      step.guidedHint,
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
        ),
        const SizedBox(height: 18),

        // Sentence Starters
        Text(
          'Quick sentence starters',
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: step.sentenceStarters.map((starter) {
            return ActionChip(
              avatar: Icon(
                Icons.edit_note_rounded,
                size: 16,
                color: colors.primary,
              ),
              label: Text(starter),
              onPressed: () => _insertText(starter),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),

        // Composer
        PressableCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your response',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _composerController,
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (value) {
                  _drafts[_stepIndex] = value;
                  setState(() {});
                },
                decoration: const InputDecoration(
                  hintText:
                      'Write your reply here or tap a sentence starter / sample response...',
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    '$wordCount ${wordCount == 1 ? 'word' : 'words'}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  if (_composerController.text.isNotEmpty)
                    TextButton(
                      onPressed: () => setState(() {
                        _composerController.clear();
                        _drafts.remove(_stepIndex);
                        _feedbacks.remove(_stepIndex);
                      }),
                      child: const Text('Clear'),
                    ),
                  FilledButton.icon(
                    onPressed: _analyzeReply,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                    icon: const Icon(Icons.analytics_outlined, size: 17),
                    label: const Text('Analyze reply'),
                  ),
                ],
              ),
            ],
          ),
        ),

        if (feedback != null) ...[
          const SizedBox(height: 12),
          FadeSlideIn(
            child: PressableCard(
              borderColor: colors.primary.withValues(alpha: 0.32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ProgressRing(
                        progress: feedback.overall / 100,
                        label: '${feedback.overall}',
                        sublabel: 'score',
                        color: feedback.overall >= 80
                            ? AppColors.success
                            : colors.primary,
                        size: 62,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              Formatters.scoreLabel(feedback.overall),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: feedback.overall >= 80
                                    ? AppColors.success
                                    : colors.primary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              feedback.summary,
                              style: theme.textTheme.bodySmall?.copyWith(
                                height: 1.38,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Clarity ${feedback.clarity} · Empathy ${feedback.empathy} · Confidence ${feedback.confidence}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (feedback.improvements.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Next polish: ${feedback.improvements.first}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.36,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 22),

        // Sample Responses Section
        Row(
          children: [
            Expanded(
              child: Text(
                'Sample responses',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () => setState(() => _showSamples = !_showSamples),
              icon: Icon(
                _showSamples
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 16,
              ),
              label: Text(_showSamples ? 'Hide' : 'Show'),
            ),
          ],
        ),
        if (_showSamples) ...[
          const SizedBox(height: 8),
          ...step.sampleResponses.map((sample) {
            final saved = widget.controller.isPhraseSaved(sample.text);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PressableCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(
                              alpha: isDark ? 0.2 : 0.1,
                            ),
                            borderRadius: AppRadii.pillRadius,
                          ),
                          child: Text(
                            sample.label,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: colors.primary,
                            ),
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => _copyText(sample.text),
                          tooltip: 'Copy sample',
                          icon: Icon(
                            Icons.copy_outlined,
                            size: 17,
                            color: colors.onSurfaceVariant,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                        IconButton(
                          onPressed: () => widget.controller.toggleSavedPhrase(
                            phrase: sample.text,
                            context: 'Guided: ${conversation.title}',
                            category: conversation.category.label,
                          ),
                          tooltip: saved
                              ? 'Remove from phrasebook'
                              : 'Save to phrasebook',
                          icon: Icon(
                            saved
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            size: 18,
                            color: saved
                                ? colors.primary
                                : colors.onSurfaceVariant,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '"${sample.text}"',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.44,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Why it works: ${sample.whyItWorks}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.38,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: () => _insertText(sample.text),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(Icons.edit_outlined, size: 15),
                        label: const Text('Use as draft'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ],
    );
  }

  Widget _buildSummaryView(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final xpEarned = _firstTimeCompleted ? widget.conversation.xpReward : 10;
    final gold = isDark ? AppColors.accentGoldLight : AppColors.accentGold;
    final avgScore = _averageScore;

    return ListView(
      key: const ValueKey('guided_summary'),
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.09),
              shape: BoxShape.circle,
            ),
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 34,
                color: AppColors.success,
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          _firstTimeCompleted ? 'Guided practice complete' : 'Great refresher',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'You practiced all $_totalSteps turns of "${widget.conversation.title}" with ${widget.conversation.partnerName}.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                color: gold.withValues(alpha: isDark ? 0.18 : 0.12),
                borderRadius: AppRadii.pillRadius,
                border: Border.all(color: gold.withValues(alpha: 0.28)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bolt_outlined, color: gold, size: 18),
                  const SizedBox(width: 5),
                  Text(
                    '+$xpEarned XP earned',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: gold,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            if (avgScore != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: isDark ? 0.18 : 0.12),
                  borderRadius: AppRadii.pillRadius,
                ),
                child: Text(
                  'Avg score $avgScore',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          'Conversation recap',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        ...List.generate(_totalSteps, (i) {
          final step = widget.conversation.steps[i];
          final draft = (_drafts[i] ?? '').trim();
          final score = _feedbacks[i]?.overall;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: PressableCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        step.stageLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      if (score != null)
                        Text(
                          'Score $score',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.success,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${widget.conversation.partnerName}: "${step.partnerPrompt}"',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    draft.isNotEmpty
                        ? 'You: "$draft"'
                        : 'Sample practiced aloud',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontStyle:
                          draft.isEmpty ? FontStyle.italic : FontStyle.normal,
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
