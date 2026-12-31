import 'package:material_ui/material_ui.dart';

import '../models/progress.dart';
import '../models/scenario.dart';
import '../providers/talkora_controller.dart';
import '../services/feedback_analyzer.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/motion.dart';
import '../widgets/progress_ring.dart';

class _ChatEntry {
  const _ChatEntry({
    required this.isUser,
    required this.text,
    this.meta,
    this.coachTip,
    this.scoreBadge,
    this.customFeedback,
  });

  final bool isUser;
  final String text;
  final String? meta;
  final String? coachTip;
  final int? scoreBadge;
  final CommunicationFeedback? customFeedback;
}

class RoleplayScreen extends StatefulWidget {
  const RoleplayScreen({
    super.key,
    required this.controller,
    required this.scenario,
  });

  final TalkoraController controller;
  final RoleplayScenario scenario;

  @override
  State<RoleplayScreen> createState() => _RoleplayScreenState();
}

class _RoleplayScreenState extends State<RoleplayScreen> {
  final TextEditingController _composerController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late DialogueNode _currentNode;
  final List<_ChatEntry> _messages = [];
  final List<int> _clarityScores = [];
  final List<int> _empathyScores = [];
  final List<int> _confidenceScores = [];

  bool _usedCustomReply = false;
  bool _customComposerOpen = false;
  bool _finished = false;
  bool _sessionSaved = false;

  @override
  void initState() {
    super.initState();
    _startScenario();
  }

  void _startScenario() {
    _currentNode = widget.scenario.nodes.first;
    _messages
      ..clear()
      ..add(
        _ChatEntry(
          isUser: false,
          text: _currentNode.partnerLine,
          meta: '${widget.scenario.partnerName} · ${_currentNode.partnerMood}',
        ),
      );
    _clarityScores.clear();
    _empathyScores.clear();
    _confidenceScores.clear();
    _usedCustomReply = false;
    _customComposerOpen = false;
    _finished = false;
    _sessionSaved = false;
    _composerController.clear();
  }

  @override
  void dispose() {
    _composerController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: AppDurations.smooth,
        curve: Curves.easeOutCubic,
      );
    });
  }

  int _avg(List<int> list) {
    if (list.isEmpty) return 0;
    return (list.reduce((a, b) => a + b) / list.length).round();
  }

  Future<void> _selectOption(DialogueOption option) async {
    if (_finished) return;
    setState(() {
      _messages.add(
        _ChatEntry(
          isUser: true,
          text: option.text,
          meta: 'Tone: ${option.toneTag}',
          coachTip: option.coachTip,
          scoreBadge: option.averageScore,
        ),
      );
      _clarityScores.add(option.clarityScore);
      _empathyScores.add(option.empathyScore);
      _confidenceScores.add(option.confidenceScore);
      _customComposerOpen = false;
    });

    await _advance(option.nextNodeId);
  }

  Future<void> _submitCustomReply() async {
    final text = _composerController.text.trim();
    if (text.isEmpty || _finished) return;

    final feedback = FeedbackAnalyzer.analyzeReply(text);
    final nextId = _currentNode.options.isNotEmpty
        ? _currentNode.options.first.nextNodeId
        : null;

    setState(() {
      _usedCustomReply = true;
      _messages.add(
        _ChatEntry(
          isUser: true,
          text: text,
          meta: 'Your own words',
          coachTip: feedback.summary,
          scoreBadge: feedback.overall,
          customFeedback: feedback,
        ),
      );
      _clarityScores.add(feedback.clarity);
      _empathyScores.add(feedback.empathy);
      _confidenceScores.add(feedback.confidence);
      _composerController.clear();
      _customComposerOpen = false;
    });
    FocusScope.of(context).unfocus();

    await _advance(nextId);
  }

  Future<void> _advance(String? nextNodeId) async {
    if (nextNodeId == null) {
      setState(() => _finished = true);
      if (!_sessionSaved) {
        _sessionSaved = true;
        final clarity = _avg(_clarityScores);
        final empathy = _avg(_empathyScores);
        final confidence = _avg(_confidenceScores);
        final overall = ((clarity + empathy + confidence) / 3).round();
        await widget.controller.recordPracticeSession(
          PracticeSessionRecord(
            id: 'session_${DateTime.now().microsecondsSinceEpoch}',
            scenarioId: widget.scenario.id,
            scenarioTitle: widget.scenario.title,
            categoryLabel: widget.scenario.category.label,
            overallScore: overall,
            clarityScore: clarity,
            empathyScore: empathy,
            confidenceScore: confidence,
            turnsCompleted: _clarityScores.length,
            completedAt: DateTime.now(),
            usedCustomReplies: _usedCustomReply,
          ),
        );
      }
      _scrollToBottom();
      return;
    }

    final nextNode = widget.scenario.nodeById(nextNodeId);
    setState(() {
      _currentNode = nextNode;
      _messages.add(
        _ChatEntry(
          isUser: false,
          text: nextNode.partnerLine,
          meta: '${widget.scenario.partnerName} · ${nextNode.partnerMood}',
        ),
      );
    });
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final clarity = _avg(_clarityScores);
    final empathy = _avg(_empathyScores);
    final confidence = _avg(_confidenceScores);
    final overall = _clarityScores.isEmpty
        ? 0
        : ((clarity + empathy + confidence) / 3).round();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.scenario.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'With ${widget.scenario.partnerName} · ${widget.scenario.partnerRole}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => setState(_startScenario),
            tooltip: 'Restart conversation',
            icon: const Icon(Icons.replay_rounded, size: 20),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: widget.scenario.category.color
                  .withValues(alpha: isDark ? 0.14 : 0.08),
              border: Border(
                bottom: BorderSide(color: colors.outlineVariant),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.flag_outlined,
                  size: 16,
                  color: widget.scenario.category.color,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Goal: ${widget.scenario.objective}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 22),
              children: [
                ...List.generate(
                  _messages.length,
                  (i) => FadeSlideIn(
                    key: ValueKey('msg_$i'),
                    duration: AppDurations.normal,
                    offsetY: 8,
                    child: _buildMessageBubble(context, _messages[i]),
                  ),
                ),
                if (_finished) ...[
                  const SizedBox(height: 12),
                  FadeSlideIn(
                    child: _buildSummaryCard(
                      context,
                      overall: overall,
                      clarity: clarity,
                      empathy: empathy,
                      confidence: confidence,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (!_finished) _buildResponseDock(context),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(BuildContext context, _ChatEntry entry) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final gold = isDark ? AppColors.accentGoldLight : AppColors.accentGold;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment:
            entry.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          if (entry.meta != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4, left: 6, right: 6),
              child: Text(
                entry.meta!,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          Container(
            constraints: const BoxConstraints(maxWidth: 330),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            decoration: BoxDecoration(
              color: entry.isUser
                  ? (isDark ? const Color(0xFF145959) : AppColors.primary)
                  : colors.surface,
              border: entry.isUser
                  ? null
                  : Border.all(color: colors.outlineVariant),
              boxShadow: entry.isUser ? const [] : AppShadows.soft(theme.brightness),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(AppRadii.lg),
                topRight: const Radius.circular(AppRadii.lg),
                bottomLeft: Radius.circular(entry.isUser ? AppRadii.lg : 5),
                bottomRight: Radius.circular(entry.isUser ? 5 : AppRadii.lg),
              ),
            ),
            child: Text(
              entry.text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: entry.isUser ? Colors.white : colors.onSurface,
                height: 1.44,
              ),
            ),
          ),
          if (entry.coachTip != null) ...[
            const SizedBox(height: 6),
            Container(
              constraints: const BoxConstraints(maxWidth: 330),
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: gold.withValues(alpha: isDark ? 0.14 : 0.09),
                borderRadius: BorderRadius.circular(AppRadii.md),
                border: Border.all(color: gold.withValues(alpha: 0.25)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.auto_awesome_outlined, size: 14, color: gold),
                      const SizedBox(width: 5),
                      Text(
                        'Coach feedback',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: gold,
                        ),
                      ),
                      const Spacer(),
                      if (entry.scoreBadge != null)
                        Text(
                          '${entry.scoreBadge}/100',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: gold,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    entry.coachTip!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurface,
                      height: 1.4,
                    ),
                  ),
                  if (entry.customFeedback != null &&
                      entry.customFeedback!.improvements.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      'Tip: ${entry.customFeedback!.improvements.first}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResponseDock(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(color: colors.outlineVariant),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _customComposerOpen
                        ? 'Draft your own reply (scored offline)'
                        : 'Hint: ${_currentNode.goalHint}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () =>
                      setState(() => _customComposerOpen = !_customComposerOpen),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  icon: Icon(
                    _customComposerOpen
                        ? Icons.list_alt_outlined
                        : Icons.edit_note_rounded,
                    size: 18,
                  ),
                  label: Text(_customComposerOpen ? 'Choices' : 'Write mine'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            AnimatedSwitcher(
              duration: AppDurations.fast,
              child: _customComposerOpen
                  ? Row(
                      key: const ValueKey('composer'),
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _composerController,
                            minLines: 1,
                            maxLines: 3,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              hintText: 'Type what you would actually say...',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          onPressed: _submitCustomReply,
                          icon: const Icon(Icons.arrow_upward_rounded),
                          tooltip: 'Send reply',
                        ),
                      ],
                    )
                  : Column(
                      key: const ValueKey('options'),
                      children: _currentNode.options.map((option) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () => _selectOption(option),
                              style: OutlinedButton.styleFrom(
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.md),
                                ),
                              ),
                              child: Text(
                                option.text,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurface,
                                  fontWeight: FontWeight.w500,
                                  height: 1.38,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context, {
    required int overall,
    required int clarity,
    required int empathy,
    required int confidence,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return PressableCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              ProgressRing(
                progress: overall / 100,
                label: '$overall',
                sublabel: 'score',
                size: 82,
                color: overall >= 80 ? AppColors.success : colors.primary,
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Formatters.scoreLabel(overall),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Saved to your history · +${widget.scenario.xpReward} XP earned',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _ScoreBar(label: 'Clarity', value: clarity, color: AppColors.accentBlue),
          const SizedBox(height: 12),
          _ScoreBar(label: 'Empathy', value: empathy, color: AppColors.secondary),
          const SizedBox(height: 12),
          _ScoreBar(
            label: 'Confidence',
            value: confidence,
            color: colors.primary,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(_startScenario),
                  icon: const Icon(Icons.replay_rounded, size: 17),
                  label: const Text('Try again'),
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
    );
  }
}

class _ScoreBar extends StatelessWidget {
  const _ScoreBar({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Row(
          children: [
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Text(
              '$value / 100',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SmoothProgressBar(
          value: value / 100,
          color: color,
          height: 7,
        ),
      ],
    );
  }
}
